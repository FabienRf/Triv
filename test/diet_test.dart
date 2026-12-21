import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:suivi/core/models/period.dart';
import 'package:suivi/data/backup/backup_service.dart';
import 'package:suivi/data/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  Future<Food> seedFood(String name,
      {double calories = 100,
      double protein = 5,
      double fat = 3,
      double carbs = 20}) {
    return database.addFood(
      name: name,
      calories: calories,
      protein: protein,
      fat: fat,
      carbs: carbs,
      servingSize: '1 portion',
    );
  }

  DateTime today() => dateOnly(DateTime.now());

  Future<int> foodCount() async =>
      (await (database.select(database.foods)).get()).length;

  test('seed : la base alimentaire est insérée et idempotente', () async {
    await database.ensureFoodSeed();
    final count = await (database.select(database.foods)).get();
    expect(count.length, 374, reason: 'Le seed contient 374 aliments');

    await database.ensureFoodSeed();
    final again = await (database.select(database.foods)).get();
    expect(again.length, 374, reason: 'ensureFoodSeed ne duplique pas');
  });

  test('searchFoods : recherche insensible à la casse et vides corrects',
      () async {
    await database.ensureFoodSeed();
    final seeded = await foodCount();
    expect(seeded, 374);

    final bacon = await database.searchFoods('bacon');
    expect(bacon, isNotEmpty);
    expect(bacon.first.name.toLowerCase(), contains('bacon'));

    final vide = await database.searchFoods('zzzztoujours-absent');
    expect(vide, isEmpty);

    final tout = await database.searchFoods('   ');
    expect(tout.length, seeded);
  });

  test('repas : ajout, totaux du jour, liste détaillée, modification',
      () async {
    final day = today();
    final banane = await seedFood('Banane', calories: 95);
    final pomme = await seedFood('Pomme', calories: 52, protein: 1);

    await database.saveMeal(
      day: day,
      type: 'breakfast',
      time: '08:30',
      items: [
        (food: banane, quantity: 2),
        (food: pomme, quantity: 1),
      ],
    );

    final meals = await database.mealsForDay(day);
    expect(meals, hasLength(1));
    expect(meals.first.type, 'breakfast');
    expect(meals.first.time, '08:30');

    final totals = await database.totalsForDay(day);
    expect(totals.kcal, closeTo(95 * 2 + 52, 0.001));
    expect(totals.protein, closeTo(5 * 2 + 1, 0.001));

    final detailed = await database.mealsDetailedForDay(day);
    expect(detailed, hasLength(1));
    expect(detailed.first.items, hasLength(2));
    expect(detailed.first.kcal, closeTo(95 * 2 + 52, 0.001));

    // Modification : on retire la pomme et on change l'heure.
    await database.saveMeal(
      id: detailed.first.meal.id,
      day: day,
      type: 'dinner',
      time: '19:00',
      items: [
        (food: banane, quantity: 3),
      ],
    );
    final updated = await database.mealsForDay(day);
    expect(updated, hasLength(1));
    expect(updated.first.type, 'dinner');
    expect(updated.first.time, '19:00');
    final updatedDetailed = await database.mealsDetailedForDay(day);
    expect(updatedDetailed.first.items, hasLength(1));
    expect(updatedDetailed.first.kcal, closeTo(95 * 3, 0.001));
  });

  test('repas : suppression totale et kcal par jour sur une plage', () async {
    final day1 = today();
    final day2 = day1.add(const Duration(days: 1));
    final riz = await seedFood('Riz', calories: 200, protein: 4);
    final poulet = await seedFood('Poulet', calories: 150, protein: 25);

    await database.saveMeal(
      day: day1,
      type: 'lunch',
      time: '12:00',
      items: [
        (food: riz, quantity: 1),
        (food: poulet, quantity: 1),
      ],
    );
    await database.saveMeal(
      day: day2,
      type: 'snack',
      time: '16:00',
      items: [
        (food: poulet, quantity: 0.5),
      ],
    );

    final byDay = await database.kcalByDayBetween(day1, day2);
    expect(byDay[day1], closeTo(350, 0.001));
    expect(byDay[day2], closeTo(75, 0.001));

    final meal1 = (await database.mealsForDay(day1)).single;
    await database.deleteMeal(meal1.id);
    expect(await database.mealsForDay(day1), isEmpty);
    expect(await database.mealItemsForMeal(meal1.id), isEmpty);
    expect((await database.mealsForDay(day2)).length, 1);
  });

  test('objectifs journaliers : création par défaut puis mise à jour',
      () async {
    // Aucune ligne tant que l'utilisateur n'a pas enregistré d'objectif.
    final none = await database.dailyGoalsRow();
    expect(none, isNull);

    await database.setDailyGoals(
      calories: 1800,
      protein: 100,
      fat: 60,
      carbs: 200,
    );
    final updated = await database.dailyGoalsRow();
    expect(updated!.calories, 1800);
    expect(updated.protein, 100);
    expect(updated.fat, 60);
    expect(updated.carbs, 200);

    // Idempotent : reprise, pas de doublon.
    final count =
        (await (database.select(database.dailyGoals)).get()).length;
    expect(count, 1);
  });

  test('backup : export/import des tables alimentaires', () async {
    final day = today();
    await database.ensureFoodSeed();
    final seeded = await foodCount();
    final avoine = await seedFood('Avoine', calories: 150, protein: 6);
    await database.saveMeal(
      day: day,
      type: 'breakfast',
      time: '08:00',
      items: [
        (food: avoine, quantity: 1.5),
      ],
    );
    await database.setDailyGoals(
      calories: 1800,
      protein: 100,
      fat: 60,
      carbs: 200,
    );

    final backup = await BackupService(database).exportJson();
    expect(backup['foods'], isNotEmpty);
    expect((backup['foods'] as List), hasLength(seeded + 1));
    expect((backup['meals'] as List), hasLength(1));
    expect((backup['meal_items'] as List), hasLength(1));
    expect((backup['daily_goals'] as List), hasLength(1));

    await database.close();
    database = AppDatabase.forTesting(NativeDatabase.memory());

    await BackupService(database).importBackup(backup);

    final foods = await database.allFoods();
    expect(foods.length, seeded + 1);
    final avoineRestored =
        foods.where((f) => f.name == 'Avoine').single;

    final detailed = await database.mealsDetailedForDay(day);
    expect(detailed, hasLength(1));
    expect(detailed.first.items, hasLength(1));
    expect(detailed.first.items.first.food.id, avoineRestored.id);
    expect(detailed.first.items.first.kcal, closeTo(150 * 1.5, 0.001));

    final goals = await database.dailyGoalsRow();
    expect(goals, isNotNull);
    expect(goals!.calories, 1800);
    expect(goals.protein, 100);
  });

  test('backup : un ancien fichier avec habitudes s’importe sans erreur',
      () async {
    await database.ensureFoodSeed();
    await database.setAccountName('Nadia');

    // Part d'un backup réel, auquel on réinjecte les sections du bloc
    // Habitudes des anciennes versions : elles doivent être ignorées.
    final oldBackup = await BackupService(database).exportJson();
    oldBackup['habits'] = <dynamic>[
      {'id': 1, 'name': 'Boire de l’eau', 'active': true,
          'frequencyDays': 1},
      {'id': 2, 'name': 'Lire', 'active': false, 'frequencyDays': 3},
    ];
    oldBackup['habit_logs'] = <dynamic>[
      {'id': 1, 'habitId': 1, 'day': '2026-01-01 00:00:00', 'checked': true},
    ];

    await BackupService(database).importBackup(oldBackup);
    expect(await database.getAccountName(), 'Nadia');
    expect(await foodCount(), 374);
  });

  test('backup : un fichier sans la colonne de couleur principale s’importe',
      () async {
    await database.ensureFoodSeed();
    await database.setAccountName('Nadia');
    await database.setPrimaryColor('#7D5260');

    // Sauvegarde produite par une version antérieure à la couleur
    // personnalisée : la clé `primaryColor` est absente du compte.
    final oldBackup = await BackupService(database).exportJson();
    for (final row in oldBackup['account'] as List) {
      (row as Map<String, dynamic>).remove('primaryColor');
    }

    await database.close();
    database = AppDatabase.forTesting(NativeDatabase.memory());

    await BackupService(database).importBackup(oldBackup);
    expect(await database.getAccountName(), 'Nadia');
    expect(
      await database.getPrimaryColor(),
      '',
      reason: 'la couleur principale revient à sa valeur par défaut',
    );

    // L'import d'un fichier récent conserve la couleur choisie.
    final recent = await BackupService(database).exportJson();
    (recent['account'] as List).first['primaryColor'] = '#1B6E3C';
    await BackupService(database).importBackup(recent);
    expect(await database.getPrimaryColor(), '#1B6E3C');
  });

  test('migration : une base existante (schéma 6) avec habitudes est mise à jour '
      'sans erreur', () async {
    // Base telle qu'installée avant le retrait du bloc Habitudes (schéma 6,
    // tables habits/habit_logs peuplées + compte existant).
    final dir = await Directory.systemTemp.createTemp('suivi-migration');
    final file = File('${dir.path}/suivi.db');
    final raw = NativeDatabase(file);
    await raw.ensureOpen(_RawUser());
    await raw.runCustom('CREATE TABLE account (id INTEGER PRIMARY KEY '
        'AUTOINCREMENT, name TEXT NOT NULL DEFAULT "", dark_mode INTEGER NOT '
        'NULL DEFAULT 0, language TEXT NOT NULL DEFAULT "")');
    await raw.runCustom('INSERT INTO account (id, name) VALUES (1, '
        '"Nadia")');
    await raw.runCustom('CREATE TABLE habits (id INTEGER PRIMARY KEY '
        'AUTOINCREMENT, name TEXT NOT NULL, active INTEGER NOT NULL DEFAULT 1, '
        'frequency_days INTEGER NOT NULL DEFAULT 1, creation_date INTEGER '
        'NOT NULL)');
    await raw.runCustom('INSERT INTO habits (id, name, creation_date) '
        'VALUES (1, "Lire", 1720000000)');
    await raw.runCustom('CREATE TABLE habit_logs (id INTEGER PRIMARY KEY '
        'AUTOINCREMENT, habit_id INTEGER NOT NULL, day INTEGER NOT NULL, '
        'checked INTEGER NOT NULL DEFAULT 0)');
    await raw.runCustom(
        'INSERT INTO habit_logs (habit_id, day, checked) VALUES (1, '
        '1720000001, 1)');
    await raw.runCustom('PRAGMA user_version = 6');
    await raw.close();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    expect(await db.getAccountName(), 'Nadia');

    final tables =
        (await db.customSelect("SELECT name FROM sqlite_master WHERE type = "
                    "'table'")
                .get())
            .map((r) => r.read<String>('name'))
            .toSet();
    expect(tables, isNot(contains('habits')));
    expect(tables, isNot(contains('habit_logs')));

    // La colonne de couleur principale est ajoutée et vide par défaut.
    expect(await db.getPrimaryColor(), '');
    await db.setPrimaryColor('#1B6E3C');
    expect(await db.getPrimaryColor(), '#1B6E3C');
    expect(await db.getAccountName(), 'Nadia');

    final version =
        (await db.customSelect('PRAGMA user_version').get()).single;
    expect(version.read<int>('user_version'), db.schemaVersion);

    await db.close();
    await dir.delete(recursive: true);
  });
}

/// Utilisateur minimal pour ouvrir un exécuteur raw (pré-migration) sans
/// exécuter la machine de migration de drift.
class _RawUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 8;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {}
}