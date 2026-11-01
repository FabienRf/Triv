import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sq;

import 'package:suivi/core/models/period.dart';
import 'package:suivi/core/theme/app_theme.dart';
import 'package:suivi/data/database/app_database.dart';
import 'package:suivi/screens/home_page.dart';

int _epoch(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

/// Tables de base, communes a toutes les versions.
void _createCoreTables(sq.Database db) {
  db.execute(
    'CREATE TABLE sleep_entries (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'day INTEGER NOT NULL UNIQUE, bedtime INTEGER NOT NULL, '
    'sleep_time INTEGER NOT NULL, wake_time INTEGER NOT NULL, '
    'feeling INTEGER NOT NULL DEFAULT 3)',
  );
  db.execute(
    'CREATE TABLE weight_entries (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'day INTEGER NOT NULL UNIQUE, weight_kg REAL NOT NULL)',
  );
  db.execute(
    'CREATE TABLE weight_goal (id INTEGER NOT NULL PRIMARY KEY, '
    'target_weight REAL NOT NULL, start_date INTEGER NOT NULL, '
    'starting_weight REAL NOT NULL)',
  );
}

/// Tables d'alimentation introduites en version 4 (sans `name_fr`, ajoute
/// en version 6).
void _createFoodTables(sq.Database db, {bool withFrenchName = false}) {
  db.execute(
    'CREATE TABLE foods (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'name TEXT NOT NULL, calories REAL NOT NULL, protein REAL NOT NULL, '
    'fat REAL NOT NULL, carbs REAL NOT NULL, serving_size TEXT NULL, '
    'created_at INTEGER NOT NULL'
    '${withFrenchName ? ', name_fr TEXT NULL' : ''})',
  );
  db.execute(
    'CREATE TABLE meals (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'day INTEGER NOT NULL, type TEXT NOT NULL, time TEXT NOT NULL DEFAULT "", '
    'note TEXT NULL)',
  );
  db.execute(
    'CREATE TABLE meal_items (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'meal_id INTEGER NOT NULL, food_id INTEGER NOT NULL, '
    'quantity REAL NOT NULL DEFAULT 1.0)',
  );
  db.execute(
    'CREATE TABLE daily_goals (id INTEGER NOT NULL PRIMARY KEY, '
    'calories REAL NOT NULL DEFAULT 2000.0, protein REAL NOT NULL DEFAULT 120.0, '
    'fat REAL NOT NULL DEFAULT 70.0, carbs REAL NOT NULL DEFAULT 250.0)',
  );
}

/// Version 1 : ni `dark_mode`, ni tables d'alimentation.
sq.Database _legacyV1() {
  final db = sq.sqlite3.openInMemory();
  db.execute(
    'CREATE TABLE account (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'name TEXT NOT NULL DEFAULT "")',
  );
  _createCoreTables(db);
  db.execute('PRAGMA user_version = 1;');
  return db;
}

/// Version 3 : `dark_mode` existe, mais pas les tables d'alimentation ni les
/// colonnes `language` / `primary_color`.
sq.Database _legacyV3() {
  final db = sq.sqlite3.openInMemory();
  db.execute(
    'CREATE TABLE account (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'name TEXT NOT NULL DEFAULT "", dark_mode INTEGER NOT NULL DEFAULT 0)',
  );
  _createCoreTables(db);
  db.execute('PRAGMA user_version = 3;');
  return db;
}

/// Version 4 : les tables d'alimentation existent, `foods` n'a pas encore la
/// colonne `name_fr` (ajoutee en version 6).
sq.Database _legacyV4() {
  final db = sq.sqlite3.openInMemory();
  db.execute(
    'CREATE TABLE account (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'name TEXT NOT NULL DEFAULT "", dark_mode INTEGER NOT NULL DEFAULT 0)',
  );
  _createCoreTables(db);
  _createFoodTables(db);
  db.execute('PRAGMA user_version = 4;');
  return db;
}

/// Version 6 : `language` et `name_fr` existent deja.
sq.Database _legacyV6() {
  final db = sq.sqlite3.openInMemory();
  db.execute(
    'CREATE TABLE account (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'name TEXT NOT NULL DEFAULT "", dark_mode INTEGER NOT NULL DEFAULT 0, '
    'language TEXT NOT NULL DEFAULT "")',
  );
  _createCoreTables(db);
  _createFoodTables(db, withFrenchName: true);
  db.execute('PRAGMA user_version = 6;');
  return db;
}

/// Insere des donnees dans une base ancienne.
void _fillLegacyData(sq.Database db, {String name = 'Nadia'}) {
  db.execute("INSERT INTO account (id, name) VALUES (1, '$name')");
  db.execute(
    'INSERT INTO sleep_entries (day, bedtime, sleep_time, wake_time, feeling) '
    'VALUES (${_epoch(DateTime(2026, 9, 20))}, 1380, 1410, 420, 4)',
  );
  db.execute(
    'INSERT INTO weight_entries (day, weight_kg) '
    'VALUES (${_epoch(DateTime(2026, 9, 20))}, 82.5)',
  );
  db.execute(
    'INSERT INTO weight_goal (id, target_weight, start_date, starting_weight) '
    'VALUES (1, 80, ${_epoch(DateTime(2026, 9, 1))}, 85)',
  );
}

/// Ouvre une base ancienne avec la classe courante : c'est l'ouverture qui
/// declenche la migration.
Future<AppDatabase> _open(sq.Database db) async {
  final database = AppDatabase.forTesting(NativeDatabase.opened(db));
  // Force l'ouverture (et donc la migration).
  await database.accountRow();
  return database;
}

void main() {
  group('migration d\'une base existante', () {
    test('v3 -> v8 : la base s\'ouvre et les donnees sont conservees', () async {
      final db = _legacyV3();
      _fillLegacyData(db);

      final database = await _open(db);

      // Les donnees d'origine sont intactes.
      expect(await database.getAccountName(), 'Nadia');
      final sleep = await database.getSleepEntryForDay(DateTime(2026, 9, 20));
      expect(sleep, isNotNull);
      expect(sleep!.bedtime, 1380);
      expect(sleep.wakeTime, 420);
      expect(sleep.feeling, 4);
      final weight = await database.weightEntryForDay(DateTime(2026, 9, 20));
      expect(weight?.weightKg, 82.5);
      final goal = await database.weightGoalRow();
      expect(goal?.targetWeight, 80);
      expect(goal?.startingWeight, 85);

      // Les nouvelles colonnes existent et ont une valeur par defaut.
      final account = await database.accountRow();
      expect(account?.darkMode, isFalse);
      expect(account?.language, '');
      expect(account?.primaryColor, '');

      // La table des objectifs journaliers est creable et fonctionne.
      expect(await database.dailyGoalsRow(), isNull);
      await database.setDailyGoals(
        calories: 2300,
        protein: 130,
        fat: 75,
        carbs: 260,
      );
      expect((await database.dailyGoalsRow())?.calories, 2300);

      await database.close();
    });

    test('v1 -> v8 : la migration passe par toutes les etapes', () async {
      final db = _legacyV1();
      _fillLegacyData(db);

      final database = await _open(db);

      expect(await database.getAccountName(), 'Nadia');
      final account = await database.accountRow();
      expect(account?.darkMode, isFalse);
      expect(account?.language, '');
      expect(account?.primaryColor, '');
      final weight = await database.weightEntryForDay(DateTime(2026, 9, 20));
      expect(weight?.weightKg, 82.5);

      await database.close();
    });

    test('v4 -> v8 : name_fr est ajoutee sans perdre les aliments', () async {
      final db = _legacyV4();
      db.execute(
        "INSERT INTO foods (id, name, calories, protein, fat, carbs, serving_size, created_at) "
        "VALUES (1, 'Yaourt maison', 60, 4, 3, 5, '100 g', ${_epoch(DateTime(2026, 1, 2))})",
      );
      db.execute(
        "INSERT INTO foods (id, name, calories, protein, fat, carbs, serving_size, created_at) "
        "VALUES (2, 'Whole milk', 61, 3.2, 3.3, 4.8, '100 g', ${_epoch(DateTime(2026, 1, 2))})",
      );
      db.execute(
        "INSERT INTO account (id, name, dark_mode) VALUES (1, 'Nadia', 1)",
      );

      final database = await _open(db);
      await database.ensureFoodSeed();

      // Les donnees de l'utilisateur sont conservees.
      final account = await database.accountRow();
      expect(account?.name, 'Nadia');
      expect(account?.darkMode, isTrue, reason: 'le mode sombre est conserve');

      final foods = await database.allFoods();
      expect(foods.length, 2);
      expect(
        foods.map((f) => f.name),
        containsAll(<String>['Yaourt maison', 'Whole milk']),
      );

      // La colonne name_fr existe et le remplissage la renseigne.
      final milk = foods.firstWhere((f) => f.name == 'Whole milk');
      expect(milk.nameFr, 'Lait entier');
      final custom = foods.firstWhere((f) => f.name == 'Yaourt maison');
      expect(
        custom.nameFr,
        isNull,
        reason: 'un aliment cree par l\'utilisateur sans nom francais '
            'n\'est pas renomme',
      );

      expect(await database.searchFoods('lait'), isNotEmpty);

      await database.close();
    });

    test('v6 -> v8 : la base deja a jour ouvre sans rien casser', () async {
      final db = _legacyV6();
      db.execute(
        "INSERT INTO foods (id, name, name_fr, calories, protein, fat, carbs, serving_size, created_at) "
        "VALUES (2, 'Whole milk', 'Lait entier', 61, 3.2, 3.3, 4.8, '100 g', ${_epoch(DateTime(2026, 1, 2))})",
      );
      db.execute(
        "INSERT INTO account (id, name, dark_mode, language) "
        "VALUES (1, 'Nadia', 1, 'en')",
      );

      final database = await _open(db);
      await database.ensureFoodSeed();

      final account = await database.accountRow();
      expect(account?.name, 'Nadia');
      expect(account?.darkMode, isTrue);
      expect(account?.language, 'en');
      expect(account?.primaryColor, '');

      final milk = (await database.allFoods()).firstWhere(
        (f) => f.name == 'Whole milk',
      );
      expect(milk.nameFr, 'Lait entier');

      await database.close();
    });

    test('v7 -> v8 : la couleur principale est ajoutee', () async {
      final db = _legacyV6();
      db.execute("INSERT INTO account (id, name, dark_mode, language) "
          "VALUES (1, 'Nadia', 0, 'fr')");
      db.execute('PRAGMA user_version = 7;');
      final database = await _open(db);
      final account = await database.accountRow();
      expect(account?.primaryColor, '');
      await database.close();
    });

    test('v3 -> v8 : la base alimentaire est creee et nommee en francais',
        () async {
      final db = _legacyV3();
      final database = await _open(db);
      await database.ensureFoodSeed();

      final foods = await database.allFoods();
      expect(foods.length, greaterThan(300), reason: 'base alimentaire complete');

      // Le nom francais est desormais stocke en base...
      final milk = foods.firstWhere((f) => f.name == 'Whole milk');
      expect(milk.nameFr, 'Lait entier');

      // ... donc la recherche par le nom affiche trouve l'aliment.
      final byFr = await database.searchFoods('lait');
      expect(byFr.map((f) => f.name), contains('Whole milk'));

      await database.close();
    });

    test('la recherche ignore la casse et les accents', () async {
      final db = _legacyV3();
      final database = await _open(db);
      await database.ensureFoodSeed();

      expect(await database.searchFoods('LAIT'), isNotEmpty);
      expect(await database.searchFoods('Lait'), isNotEmpty);
      // Sans accent.
      expect(await database.searchFoods('creme'), isNotEmpty);

      await database.close();
    });
  });

  group('application lancee sur une base d\'ancienne version', () {
    testWidgets('l\'accueil affiche les donnees migrees', (tester) async {
      final db = _legacyV3();
      final today = dateOnly(DateTime.now());
      db.execute("INSERT INTO account (id, name) VALUES (1, 'Nadia')");
      db.execute(
        'INSERT INTO sleep_entries (day, bedtime, sleep_time, wake_time, feeling) '
        'VALUES (${_epoch(today.subtract(const Duration(days: 1)))}, 1380, 1410, 450, 5)',
      );
      db.execute(
        'INSERT INTO weight_entries (day, weight_kg) '
        'VALUES (${_epoch(today)}, 82.5)',
      );

      final database = await _open(db);
      await database.ensureFoodSeed();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: HomePage(database: database),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nadia'), findsOneWidget);
      expect(find.text('82,5 kg'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('menuTileSleep')),
          matching: find.text('8 h 00 · Ressenti 5/5'),
        ),
        findsOneWidget,
      );

      await database.close();
    });
  });
}
