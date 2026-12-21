import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/food_names_fr.dart';
import '../../core/utils/formats.dart';
import 'food_seed.dart';

part 'app_database.g.dart';

class Account extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withDefault(const Constant(''))();
  BoolColumn get darkMode => boolean().withDefault(const Constant(false))();
  TextColumn get language => text().withDefault(const Constant(''))();

  /// Couleur principale choisie par l'utilisateur, en `#RRGGBB`.
  /// Vide = palette par défaut de l'application.
  TextColumn get primaryColor => text().withDefault(const Constant(''))();

  /// Configuration JSON des blocs (ordre et visibilité).
  TextColumn get blockConfig => text().withDefault(const Constant(''))();

  /// Objectif journalier d'hydratation (en ml).
  IntColumn get hydrationGoalMl => integer().withDefault(const Constant(2000))();

  /// Sauvegarde automatique planifiée activée.
  BoolColumn get autoBackupEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Horodatage ISO-8601 de la dernière sauvegarde automatique réussie.
  TextColumn get lastAutoBackupAt => text().withDefault(const Constant(''))();
}

/// Entrées d'hydratation (plusieurs prises possibles par jour).
class HydrationEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get day => dateTime().withDefault(currentDateAndTime)();
  IntColumn get amountMl => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Photos alimentaires rattachées uniquement à un jour (indépendantes des repas).
class FoodPhotos extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get day => dateTime().withDefault(currentDateAndTime)();
  TextColumn get time => text().withDefault(const Constant(''))();
  TextColumn get path => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class SleepEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get day =>
      dateTime().unique().withDefault(currentDateAndTime)();
  IntColumn get bedtime => integer()();
  IntColumn get sleepTime => integer()();
  IntColumn get wakeTime => integer()();
  IntColumn get feeling => integer().withDefault(const Constant(3))();
}

class WeightEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get day => dateTime().unique().withDefault(currentDateAndTime)();
  RealColumn get weightKg => real()();
}

class WeightGoal extends Table {
  IntColumn get id => integer()();
  RealColumn get targetWeight => real()();
  DateTimeColumn get startDate => dateTime().withDefault(currentDateAndTime)();
  RealColumn get startingWeight => real()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Aliments réutilisables (base embarquée, enrichie par l'utilisateur).
class Foods extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get nameFr => text().nullable()();
  RealColumn get calories => real()();
  RealColumn get protein => real()();
  RealColumn get fat => real()();
  RealColumn get carbs => real()();
  TextColumn get servingSize => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Centres alimentaires d'un jour : petit-déjeuner, déjeuner, dîner, en-cas.
class Meals extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get day => dateTime().withDefault(currentDateAndTime)();
  TextColumn get type => text()();
  TextColumn get time => text().withDefault(const Constant(''))();
  TextColumn get note => text().nullable()();
}

/// Lignes d'aliments contenues dans un repas (M->N aliments/repas).
class MealItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get mealId =>
      integer().references(Meals, #id, onDelete: KeyAction.cascade)();
  IntColumn get foodId =>
      integer().references(Foods, #id, onDelete: KeyAction.cascade)();
  RealColumn get quantity => real().withDefault(const Constant(1.0))();
}

/// Objectifs journaliers (ligne unique, modifiable par l'utilisateur).
class DailyGoals extends Table {
  IntColumn get id => integer()();
  RealColumn get calories => real().withDefault(const Constant(2000.0))();
  RealColumn get protein => real().withDefault(const Constant(120.0))();
  RealColumn get fat => real().withDefault(const Constant(70.0))();
  RealColumn get carbs => real().withDefault(const Constant(250.0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Modèles réutilisables de repas (« Mes repas »).
class MealTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Lignes d'aliments d'un modèle de repas.
class MealTemplateItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get templateId =>
      integer().references(MealTemplates, #id, onDelete: KeyAction.cascade)();
  IntColumn get foodId =>
      integer().references(Foods, #id, onDelete: KeyAction.cascade)();
  RealColumn get quantity => real().withDefault(const Constant(1.0))();
}

/// Modèle de repas réutilisable complet, avec ses lignes et ses totaux.
class MealTemplateWithItems {
  const MealTemplateWithItems({
    required this.template,
    required this.items,
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
  });

  final MealTemplate template;
  final List<MealTemplateItemEntry> items;
  final double kcal;
  final double protein;
  final double fat;
  final double carbs;
}

/// Ligne d'un modèle de repas : aliment résolu + quantité.
class MealTemplateItemEntry {
  const MealTemplateItemEntry({required this.item, required this.food});

  final MealTemplateItem item;
  final Food food;

  double get kcal => food.calories * item.quantity;
  double get protein => food.protein * item.quantity;
  double get fat => food.fat * item.quantity;
  double get carbs => food.carbs * item.quantity;
}

/// Repas complet d'une journée, avec ses lignes d'aliments et ses totaux.
class MealWithItems {
  const MealWithItems({required this.meal, required this.items, required this.kcal, required this.protein, required this.fat, required this.carbs});

  final Meal meal;
  final List<MealItemEntry> items;
  final double kcal;
  final double protein;
  final double fat;
  final double carbs;
}

/// Ligne d'un repas : aliment résolu + quantité.
class MealItemEntry {
  const MealItemEntry({required this.item, required this.food});

  final MealItem item;
  final Food food;

  double get kcal => food.calories * item.quantity;
  double get protein => food.protein * item.quantity;
  double get fat => food.fat * item.quantity;
  double get carbs => food.carbs * item.quantity;
}

/// Ajoute une colonne a une table, si elle n'existe pas deja.
///
/// Les installations anterieures a la version 4 passent par
/// [Migrator.createAll], qui cree les tables manquantes avec le schema
/// *courant* : `foods.name_fr` existe donc deja quand la migration de la
/// version 6 tente de l'ajouter. L'`ALTER TABLE` echouait alors sur un
/// doublon de colonne et l'application ne pouvait plus demarrer.
Future<void> _addColumn(
  Migrator m,
  String table,
  String column,
  String definition,
) async {
  final info = await m.database.customSelect('PRAGMA table_info($table)').get();
  final names = info.map((row) => row.read<String>('name')).toSet();
  if (names.contains(column)) return;
  await m.database.customStatement(
    'ALTER TABLE $table ADD COLUMN $column $definition',
  );
}

@DriftDatabase(tables: [
  Account,
  SleepEntries,
  WeightEntries,
  WeightGoal,
  Foods,
  Meals,
  MealItems,
  DailyGoals,
  MealTemplates,
  MealTemplateItems,
  HydrationEntries,
  FoodPhotos,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 11;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
        onUpgrade: (m, from, to) async {
          if (from < 3) {
            await _addColumn(
              m,
              'account',
              'dark_mode',
              'INTEGER NOT NULL DEFAULT 0',
            );
          }
          if (from < 4) {
            // Les tables d'alimentation apparaissent en version 4. Elles sont
            // creees avec le schema *courant*, colonne `name_fr` comprise :
            // la migration de la version 6 ne doit donc pas tenter de
            // l'ajouter une seconde fois.
            await m.createAll();
          }
          if (from < 5) {
            await _addColumn(
              m,
              'account',
              'language',
              'TEXT NOT NULL DEFAULT ""',
            );
          }
          if (from < 6) {
            await _addColumn(m, 'foods', 'name_fr', 'TEXT NULL');
          }
          if (from < 7) {
            // Le bloc Habitudes a été retiré : on abandonne ses tables.
            await m.database.customStatement(
              'DROP TABLE IF EXISTS habit_logs',
            );
            await m.database.customStatement(
              'DROP TABLE IF EXISTS habits',
            );
          }
          if (from < 8) {
            await _addColumn(
              m,
              'account',
              'primary_color',
              'TEXT NOT NULL DEFAULT ""',
            );
          }
          if (from < 9) {
            await m.createTable(mealTemplates);
            await m.createTable(mealTemplateItems);
          }
          if (from < 10) {
            await _addColumn(
              m,
              'account',
              'block_config',
              'TEXT NOT NULL DEFAULT ""',
            );
            await _addColumn(
              m,
              'account',
              'hydration_goal_ml',
              'INTEGER NOT NULL DEFAULT 2000',
            );
            await _addColumn(
              m,
              'account',
              'auto_backup_enabled',
              'INTEGER NOT NULL DEFAULT 0',
            );
            await _addColumn(
              m,
              'account',
              'last_auto_backup_at',
              'TEXT NOT NULL DEFAULT ""',
            );
            await m.createTable(hydrationEntries);
          }
          if (from < 11) {
            await m.createTable(foodPhotos);
          }
        },
      );

  /// Insère la base alimentaire initiale uniquement si la table `foods` est
  /// vide (idempotent).
  ///
  /// S'exécute en dehors de la migration, dans une transaction unique, pour
  /// ne pas retarder l'ouverture de la base au premier lancement.
  Future<void> _seedFoods() async {
    final existing = await (select(foods)..limit(1)).getSingleOrNull();
    if (existing != null) return;
    await transaction(() async {
      for (final seed in foodSeed) {
        await into(foods).insert(
          FoodsCompanion.insert(
            name: seed.name,
            nameFr: Value(foodNamesFr[seed.name]),
            calories: seed.calories,
            protein: seed.protein,
            fat: seed.fat,
            carbs: seed.carbs,
            servingSize: Value(seed.servingSize),
          ),
        );
      }
    });
  }

  /// Assure la présence de la base alimentaire (appelé au démarrage ; couvre
  /// aussi les installations existantes dont la table est déjà créée).
  /// Remplit la colonne `name_fr` des aliments qui n'en ont pas encore.
  ///
  /// Les installations creees avant l'ajout de la colonne ne connaissent
  /// le nom francais que par le code Dart : la recherche par le nom affiche
  /// ("lait") ne trouvait donc rien. Ce remplissage est fait une seule fois,
  /// au demarrage.
  Future<void> _backfillFrenchNames() async {
    final rows = await (select(foods)..where((t) => t.nameFr.isNull())).get();
    for (final row in rows) {
      final fr = foodNamesFr[row.name];
      if (fr == null) continue;
      await (update(foods)..where((t) => t.id.equals(row.id)))
          .write(FoodsCompanion(nameFr: Value(fr)));
    }
  }

  /// Assure la presence de la base alimentaire (appelee au demarrage ; couvre
  /// aussi les installations existantes dont la table est deja creee).
  Future<void> ensureFoodSeed() async {
    await _seedFoods();
    await _backfillFrenchNames();
    await ensureBaseFoods();
  }

  /// Insere les 12 aliments classiques de base s'ils sont absents (par nom).
  /// Idempotent : un aliment deja present n'est pas duplique.
  Future<void> ensureBaseFoods() async {
    for (final seed in baseFoodSeed) {
      final existing = await (select(foods)
            ..where((t) => t.name.equals(seed.name)))
        .getSingleOrNull();
      if (existing != null) continue;
      await into(foods).insert(
        FoodsCompanion.insert(
          name: seed.name,
          nameFr: Value(foodNamesFr[seed.name]),
          calories: seed.calories,
          protein: seed.protein,
          fat: seed.fat,
          carbs: seed.carbs,
          servingSize: Value(seed.servingSize),
        ),
      );
    }
  }

  /// Les 12 aliments classiques de base, dans l'ordre de [baseFoodSeed].
  /// Retourne uniquement ceux presents en base (idempotent avec
  /// [ensureBaseFoods]).
  Future<List<Food>> baseFoods() async {
    final result = <Food>[];
    for (final seed in baseFoodSeed) {
      final row = await (select(foods)
            ..where((t) => t.name.equals(seed.name)))
        .getSingleOrNull();
      if (row != null) result.add(row);
    }
    return result;
  }

  // ---------------------------------------------------------------------
  // Account
  // ---------------------------------------------------------------------

  Future<AccountData?> accountRow() {
    return (select(account)..limit(1)).getSingleOrNull();
  }

  Future<String?> getAccountName() async {
    final row = await (select(account)..limit(1)).getSingleOrNull();
    return row?.name;
  }

  Future<bool> getDarkMode() async {
    final row = await (select(account)..limit(1)).getSingleOrNull();
    return row?.darkMode ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final existing = await (select(account)..limit(1)).getSingleOrNull();
    if (existing == null) {
      await into(account).insert(
        AccountCompanion.insert(
          id: const Value(1),
          name: const Value(''),
          darkMode: Value(value),
        ),
      );
    } else {
      await (update(account)..where((t) => t.id.equals(existing.id)))
          .write(AccountCompanion(darkMode: Value(value)));
    }
  }

  Future<void> setAccountName(String name) async {
    final existing = await (select(account)..limit(1)).getSingleOrNull();
    if (existing == null) {
      await into(account).insert(
        AccountCompanion.insert(id: const Value(1), name: Value(name)),
      );
    } else {
      await (update(account)..where((t) => t.id.equals(existing.id)))
          .write(AccountCompanion(name: Value(name)));
    }
  }

  /// Langue choisie (« fr », « en » ou vide = locale par défaut).
  Future<String> getLanguage() async {
    final row = await (select(account)..limit(1)).getSingleOrNull();
    return row?.language ?? '';
  }

  Future<void> setLanguage(String code) async {
    final existing = await (select(account)..limit(1)).getSingleOrNull();
    if (existing == null) {
      await into(account).insert(
        AccountCompanion.insert(
          id: const Value(1),
          language: Value(code),
        ),
      );
    } else {
      await (update(account)..where((t) => t.id.equals(existing.id)))
          .write(AccountCompanion(language: Value(code)));
    }
  }

  /// Couleur principale choisie par l'utilisateur, en `#RRGGBB`.
  /// Vide : la palette par défaut reste utilisée.
  Future<String> getPrimaryColor() async {
    final row = await (select(account)..limit(1)).getSingleOrNull();
    return row?.primaryColor ?? '';
  }

  Future<void> setPrimaryColor(String hex) async {
    final existing = await (select(account)..limit(1)).getSingleOrNull();
    if (existing == null) {
      await into(account).insert(
        AccountCompanion.insert(
          id: const Value(1),
          primaryColor: Value(hex),
        ),
      );
    } else {
      await (update(account)..where((t) => t.id.equals(existing.id)))
          .write(AccountCompanion(primaryColor: Value(hex)));
    }
  }

  Future<void> _upsertAccount(AccountCompanion companion) async {
    final existing = await (select(account)..limit(1)).getSingleOrNull();
    if (existing == null) {
      await into(account).insert(companion.copyWith(id: const Value(1)));
    } else {
      await (update(account)..where((t) => t.id.equals(existing.id)))
          .write(companion);
    }
  }

  Future<String> getBlockConfig() async {
    final row = await accountRow();
    return row?.blockConfig ?? '';
  }

  Future<void> setBlockConfig(String configJson) =>
      _upsertAccount(AccountCompanion(blockConfig: Value(configJson)));

  Future<int> getHydrationGoalMl() async {
    final row = await accountRow();
    return row?.hydrationGoalMl ?? 2000;
  }

  Future<void> setHydrationGoalMl(int ml) =>
      _upsertAccount(AccountCompanion(hydrationGoalMl: Value(ml)));

  Future<bool> getAutoBackupEnabled() async {
    final row = await accountRow();
    return row?.autoBackupEnabled ?? false;
  }

  Future<void> setAutoBackupEnabled(bool enabled) =>
      _upsertAccount(AccountCompanion(autoBackupEnabled: Value(enabled)));

  Future<String> getLastAutoBackupAt() async {
    final row = await accountRow();
    return row?.lastAutoBackupAt ?? '';
  }

  Future<void> setLastAutoBackupAt(String isoTimestamp) =>
      _upsertAccount(AccountCompanion(lastAutoBackupAt: Value(isoTimestamp)));

  // ---------------------------------------------------------------------
  // Hydratation
  // ---------------------------------------------------------------------

  Future<List<HydrationEntry>> hydrationEntriesForDay(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return (select(hydrationEntries)
          ..where((t) => t.day.equals(d))
          ..orderBy([(t) => OrderingTerm.desc(t.id)]))
        .get();
  }

  Future<int> hydrationTotalForDay(DateTime day) async {
    final entries = await hydrationEntriesForDay(day);
    var total = 0;
    for (final e in entries) {
      total += e.amountMl;
    }
    return total;
  }

  Future<Map<DateTime, int>> hydrationTotalsBetween(
    DateTime start,
    DateTime end,
  ) async {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    final rows = await (select(hydrationEntries)
          ..where((t) =>
              t.day.isBiggerOrEqualValue(s) &
              t.day.isSmallerOrEqualValue(e)))
        .get();
    final totals = <DateTime, int>{};
    for (final row in rows) {
      final d = DateTime(row.day.year, row.day.month, row.day.day);
      totals[d] = (totals[d] ?? 0) + row.amountMl;
    }
    return totals;
  }

  Future<int> addHydrationEntry({
    required DateTime day,
    required int amountMl,
  }) {
    final d = DateTime(day.year, day.month, day.day);
    return into(hydrationEntries).insert(
      HydrationEntriesCompanion.insert(
        day: Value(d),
        amountMl: amountMl,
      ),
    );
  }

  Future<void> deleteHydrationEntry(int id) =>
      (delete(hydrationEntries)..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------------------------
  // Photos alimentaires (rattachées uniquement au jour)
  // ---------------------------------------------------------------------

  Future<List<FoodPhoto>> foodPhotosForDay(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return (select(foodPhotos)
          ..where((t) => t.day.equals(d))
          ..orderBy([
            (t) => OrderingTerm.asc(t.time),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  Future<List<FoodPhoto>> foodPhotosBetween(DateTime start, DateTime end) {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    return (select(foodPhotos)
          ..where((t) =>
              t.day.isBiggerOrEqualValue(s) & t.day.isSmallerOrEqualValue(e))
          ..orderBy([
            (t) => OrderingTerm.asc(t.day),
            (t) => OrderingTerm.asc(t.time),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  Future<List<FoodPhoto>> allFoodPhotos() {
    return (select(foodPhotos)
          ..orderBy([
            (t) => OrderingTerm.desc(t.day),
            (t) => OrderingTerm.asc(t.time),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  Future<int> totalFoodPhotosCount() async {
    final countExp = foodPhotos.id.count();
    final query = selectOnly(foodPhotos)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<FoodPhoto> addFoodPhoto({
    required DateTime day,
    required String time,
    required String path,
  }) {
    final d = DateTime(day.year, day.month, day.day);
    return into(foodPhotos).insertReturning(
      FoodPhotosCompanion.insert(
        day: Value(d),
        time: Value(time),
        path: path,
      ),
    );
  }

  Future<void> deleteFoodPhoto(int id) =>
      (delete(foodPhotos)..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------------------------
  // Sommeil
  // ---------------------------------------------------------------------

  Future<SleepEntry?> getSleepEntryForDay(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return (select(sleepEntries)
          ..where((t) => t.day.equals(d))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<List<SleepEntry>> sleepEntriesBetween(
    DateTime start,
    DateTime end,
  ) {
    return (select(sleepEntries)
          ..where((t) =>
              t.day.isBiggerOrEqualValue(start) &
              t.day.isSmallerOrEqualValue(end))
          ..orderBy([(t) => OrderingTerm.desc(t.day)]))
        .get();
  }

  Future<void> upsertSleepEntry({
    required DateTime day,
    required int bedtime,
    required int sleepTime,
    required int wakeTime,
    required int feeling,
  }) async {
    final d = DateTime(day.year, day.month, day.day);
    final existing = await getSleepEntryForDay(d);
    if (existing == null) {
      await into(sleepEntries).insert(
        SleepEntriesCompanion.insert(
          day: Value(d),
          bedtime: bedtime,
          sleepTime: sleepTime,
          wakeTime: wakeTime,
          feeling: Value(feeling),
        ),
      );
    } else {
      await (update(sleepEntries)..where((t) => t.id.equals(existing.id))).write(
        SleepEntriesCompanion(
          bedtime: Value(bedtime),
          sleepTime: Value(sleepTime),
          wakeTime: Value(wakeTime),
          feeling: Value(feeling),
        ),
      );
    }
  }

  Future<void> deleteSleepEntry(int id) =>
      (delete(sleepEntries)..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------------------------
  // Poids
  // ---------------------------------------------------------------------

  Future<List<WeightEntry>> weightEntriesBetween(
    DateTime start,
    DateTime end,
  ) {
    return (select(weightEntries)
          ..where((t) =>
              t.day.isBiggerOrEqualValue(start) &
              t.day.isSmallerOrEqualValue(end))
          ..orderBy([(t) => OrderingTerm.asc(t.day)]))
        .get();
  }

  Future<List<WeightEntry>> allWeightEntries() =>
      (select(weightEntries)..orderBy([(t) => OrderingTerm.desc(t.day)]))
          .get();

  /// Les [limit] dernières pesées, de la plus récente à la plus ancienne.
  /// Utilisé par la page Menu pour comparer la dernière pesée à la
  /// précédente sans charger tout l'historique.
  Future<List<WeightEntry>> recentWeightEntries({int limit = 2}) {
    return (select(weightEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.day)])
          ..limit(limit))
        .get();
  }

  Future<WeightEntry?> latestWeightEntry() =>
      (select(weightEntries)..orderBy([(t) => OrderingTerm.desc(t.day)])
            ..limit(1))
        .getSingleOrNull();

  Future<WeightEntry?> weightEntryForDay(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return (select(weightEntries)
          ..where((t) => t.day.equals(d))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> upsertWeightEntry({
    required DateTime day,
    required double weightKg,
  }) async {
    final d = DateTime(day.year, day.month, day.day);
    final existing = await weightEntryForDay(d);
    if (existing == null) {
      await into(weightEntries).insert(
        WeightEntriesCompanion.insert(
          day: Value(d),
          weightKg: weightKg,
        ),
      );
    } else {
      await (update(weightEntries)..where((t) => t.id.equals(existing.id)))
          .write(WeightEntriesCompanion(weightKg: Value(weightKg)));
    }
  }

  Future<void> deleteWeightEntry(int id) =>
      (delete(weightEntries)..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------------------------
  // Objectif de poids
  // ---------------------------------------------------------------------

  Future<WeightGoalData?> weightGoalRow() =>
      (select(weightGoal)..limit(1)).getSingleOrNull();

  Future<void> setWeightGoal({
    required double targetWeight,
    required DateTime startDate,
    required double startingWeight,
  }) async {
    final existing = await weightGoalRow();
    if (existing == null) {
      await into(weightGoal).insert(
        WeightGoalCompanion.insert(
          id: const Value(1),
          targetWeight: targetWeight,
          startDate: Value(startDate),
          startingWeight: startingWeight,
        ),
      );
    } else {
      await (update(weightGoal)..where((t) => t.id.equals(existing.id)))
          .write(
        WeightGoalCompanion(
          targetWeight: Value(targetWeight),
          startDate: Value(startDate),
          startingWeight: Value(startingWeight),
        ),
      );
    }
  }

  Future<void> deleteWeightGoal() =>
      (delete(weightGoal)..where((t) => t.id.equals(1))).go();

  // ---------------------------------------------------------------------
  // Alimentation
  // ---------------------------------------------------------------------

  Future<List<Food>> allFoods() =>
      (select(foods)..orderBy([(t) => OrderingTerm.asc(t.name)])).get();

  /// Recherche d'aliments par nom (anglais ou francais), insensible a la
  /// casse et aux accents.
  ///
  /// Le filtrage est fait en Dart : `lower()` de SQLite ne gere que l'ASCII,
  /// donc "epinard" ne trouverait pas "Epinards" et "creme" ne trouverait
  /// pas "Creme fraiche". La table alimentaire est de taille modeste, le
  /// filtrage en memoire ne coute rien.
  Future<List<Food>> searchFoods(String query) async {
    final q = foldDiacritics(query.trim().toLowerCase());
    if (q.isEmpty) return allFoods();
    final all = await allFoods();
    return all.where((f) {
      if (foldDiacritics(f.name.toLowerCase()).contains(q)) return true;
      final fr = f.nameFr;
      if (fr == null) return false;
      return foldDiacritics(fr.toLowerCase()).contains(q);
    }).toList();
  }

  /// Aliments utilises recemment, du plus recent au plus ancien.
  ///
  /// Se base sur les lignes [MealItems] les plus recentes.
  Future<List<Food>> recentFoods({int limit = 20}) async {
    final items = await (select(mealItems)
          ..orderBy([(t) => OrderingTerm.desc(t.id)])
          ..limit(100))
        .get();
    if (items.isEmpty) return const [];
    final seen = <int>{};
    final ids = <int>[];
    for (final item in items) {
      if (seen.add(item.foodId)) {
        ids.add(item.foodId);
        if (ids.length >= limit) break;
      }
    }
    final result = await (select(foods)..where((t) => t.id.isIn(ids))).get();
    result.sort((a, b) => ids.indexOf(a.id).compareTo(ids.indexOf(b.id)));
    return result;
  }

  /// Aliments les plus frequents sur les [days] derniers jours.
  Future<List<Food>> favoriteFoods({int days = 10, int limit = 10}) async {
    final start = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day - days,
    );
    final mealRows = await (select(meals)
          ..where((t) => t.day.isBiggerOrEqualValue(start)))
        .get();
    if (mealRows.isEmpty) return const [];
    final mealIds = mealRows.map((m) => m.id).toSet().cast<int>();
    final items = await (select(mealItems)
          ..where((t) => t.mealId.isIn(mealIds)))
        .get();
    if (items.isEmpty) return const [];
    final counts = <int, int>{};
    for (final item in items) {
      counts[item.foodId] = (counts[item.foodId] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topIds =
        sorted.take(limit).map((e) => e.key).toList().cast<int>();
    final result =
        await (select(foods)..where((t) => t.id.isIn(topIds))).get();
    result.sort((a, b) => topIds.indexOf(a.id).compareTo(topIds.indexOf(b.id)));
    return result;
  }

  Future<Food> addFood({
    required String name,
    String? nameFr,
    required double calories,
    required double protein,
    required double fat,
    required double carbs,
    String? servingSize,
  }) =>
      into(foods).insertReturning(
        FoodsCompanion.insert(
          name: name,
          nameFr: Value(nameFr),
          calories: calories,
          protein: protein,
          fat: fat,
          carbs: carbs,
          servingSize: Value(servingSize),
        ),
      );

  Future<void> updateFood({
    required int id,
    required String name,
    String? nameFr,
    required double calories,
    required double protein,
    required double fat,
    required double carbs,
    String? servingSize,
  }) async {
    await (update(foods)..where((t) => t.id.equals(id))).write(
      FoodsCompanion(
        name: Value(name),
        nameFr: Value(nameFr),
        calories: Value(calories),
        protein: Value(protein),
        fat: Value(fat),
        carbs: Value(carbs),
        servingSize: Value(servingSize),
      ),
    );
  }

  Future<void> deleteFood(int id) async {
    await (delete(foods)..where((t) => t.id.equals(id))).go();
  }

  Future<void> saveMeal({
    int? id,
    required DateTime day,
    required String type,
    required String time,
    String? note,
    required List<({Food food, double quantity})> items,
  }) async {
    await transaction(() async {
      int mealId = id ?? -1;
      if (id != null) {
        await (update(meals)..where((t) => t.id.equals(id))).write(
          MealsCompanion(
            day: Value(day),
            type: Value(type),
            time: Value(time),
            note: Value(note),
          ),
        );
        await (delete(mealItems)..where((t) => t.mealId.equals(id))).go();
        mealId = id;
      } else {
        mealId = await into(meals).insert(
          MealsCompanion.insert(
            day: Value(day),
            type: type,
            time: Value(time),
            note: Value(note),
          ),
        );
      }
      for (final entry in items) {
        await into(mealItems).insert(
          MealItemsCompanion.insert(
            mealId: mealId,
            foodId: entry.food.id,
            quantity: Value(entry.quantity),
          ),
        );
      }
    });
  }

  Future<void> deleteMeal(int id) async {
    await transaction(() async {
      await (delete(mealItems)..where((t) => t.mealId.equals(id))).go();
      await (delete(meals)..where((t) => t.id.equals(id))).go();
    });
  }

  Future<List<Meal>> mealsForDay(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return (select(meals)
          ..where((t) => t.day.equals(d))
          ..orderBy([
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  Future<List<MealItem>> mealItemsForMeal(int mealId) {
    return (select(mealItems)
          ..where((t) => t.mealId.equals(mealId))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Future<Food?> foodForId(int id) =>
      (select(foods)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Total (kcal, protéines, lipides, glucides) pour un jour donné.
  Future<({double kcal, double protein, double fat, double carbs})>
      totalsForDay(DateTime day) async {
    final detailed = await mealsDetailedForDay(day);
    var kcal = 0.0;
    var protein = 0.0;
    var fat = 0.0;
    var carbs = 0.0;
    for (final m in detailed) {
      kcal += m.kcal;
      protein += m.protein;
      fat += m.fat;
      carbs += m.carbs;
    }
    return (kcal: kcal, protein: protein, fat: fat, carbs: carbs);
  }

  /// Hydrate une liste de repas avec leurs lignes d'aliments et totaux en
  /// deux requêtes groupées (évite le schéma N+1).
  Future<List<MealWithItems>> _hydrateMeals(List<Meal> mealRows) async {
    if (mealRows.isEmpty) return const [];
    final mealIds = [for (final m in mealRows) m.id];
    final items = await (select(mealItems)
          ..where((t) => t.mealId.isIn(mealIds))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();

    final foodIds = items.map((i) => i.foodId).toSet().toList();
    final foodMap = <int, Food>{};
    if (foodIds.isNotEmpty) {
      final foodRows =
          await (select(foods)..where((t) => t.id.isIn(foodIds))).get();
      for (final f in foodRows) {
        foodMap[f.id] = f;
      }
    }

    final itemsByMeal = <int, List<MealItemEntry>>{};
    for (final item in items) {
      final food = foodMap[item.foodId];
      if (food == null) continue;
      itemsByMeal
          .putIfAbsent(item.mealId, () => [])
          .add(MealItemEntry(item: item, food: food));
    }

    return [
      for (final meal in mealRows)
        _buildMealWithItems(meal, itemsByMeal[meal.id] ?? const []),
    ];
  }

  MealWithItems _buildMealWithItems(Meal meal, List<MealItemEntry> entries) {
    var kcal = 0.0;
    var protein = 0.0;
    var fat = 0.0;
    var carbs = 0.0;
    for (final e in entries) {
      kcal += e.kcal;
      protein += e.protein;
      fat += e.fat;
      carbs += e.carbs;
    }
    return MealWithItems(
      meal: meal,
      items: entries,
      kcal: kcal,
      protein: protein,
      fat: fat,
      carbs: carbs,
    );
  }

  /// Repas détaillés d'un jour (avec aliments résolus et totaux),
  /// classés chronologiquement (par id = ordre de saisie).
  Future<List<MealWithItems>> mealsDetailedForDay(DateTime day) async {
    final rows = await mealsForDay(day);
    return _hydrateMeals(rows);
  }

  /// Repas détaillés sur une plage de dates inclusive `[start, end]`,
  /// classés par ordre de saisie.
  Future<List<MealWithItems>> mealsDetailedBetween(
    DateTime start,
    DateTime end,
  ) async {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    final rows = await (select(meals)
          ..where((t) =>
              t.day.isBiggerOrEqualValue(s) &
              t.day.isSmallerOrEqualValue(e))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    return _hydrateMeals(rows);
  }

  /// Totaux calendaires (date -> kcal) sur une plage.
  Future<Map<DateTime, double>> kcalByDayBetween(
    DateTime start,
    DateTime end,
  ) async {
    final detailed = await mealsDetailedBetween(start, end);
    final map = <DateTime, double>{};
    for (final m in detailed) {
      final d = DateTime(m.meal.day.year, m.meal.day.month, m.meal.day.day);
      map[d] = (map[d] ?? 0) + m.kcal;
    }
    return map;
  }

  // ---------------------------------------------------------------------
  // Modèles réutilisables de repas (« Mes repas »)
  // ---------------------------------------------------------------------

  Future<List<MealTemplateWithItems>> allMealTemplatesDetailed() async {
    final rows = await (select(mealTemplates)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    if (rows.isEmpty) return const [];

    final templateIds = [for (final t in rows) t.id];
    final items = await (select(mealTemplateItems)
          ..where((t) => t.templateId.isIn(templateIds))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();

    final foodIds = items.map((i) => i.foodId).toSet().toList();
    final foodMap = <int, Food>{};
    if (foodIds.isNotEmpty) {
      final foodRows =
          await (select(foods)..where((t) => t.id.isIn(foodIds))).get();
      for (final f in foodRows) {
        foodMap[f.id] = f;
      }
    }

    final itemsByTemplate = <int, List<MealTemplateItemEntry>>{};
    for (final item in items) {
      final food = foodMap[item.foodId];
      if (food == null) continue;
      itemsByTemplate
          .putIfAbsent(item.templateId, () => [])
          .add(MealTemplateItemEntry(item: item, food: food));
    }

    return [
      for (final tpl in rows)
        _buildTemplateWithItems(tpl, itemsByTemplate[tpl.id] ?? const []),
    ];
  }

  MealTemplateWithItems _buildTemplateWithItems(
    MealTemplate template,
    List<MealTemplateItemEntry> entries,
  ) {
    var kcal = 0.0;
    var protein = 0.0;
    var fat = 0.0;
    var carbs = 0.0;
    for (final e in entries) {
      kcal += e.kcal;
      protein += e.protein;
      fat += e.fat;
      carbs += e.carbs;
    }
    return MealTemplateWithItems(
      template: template,
      items: entries,
      kcal: kcal,
      protein: protein,
      fat: fat,
      carbs: carbs,
    );
  }

  Future<int> saveMealTemplate({
    int? id,
    required String name,
    required String type,
    required List<({Food food, double quantity})> items,
  }) async {
    return transaction(() async {
      late final int templateId;
      if (id != null) {
        await (update(mealTemplates)..where((t) => t.id.equals(id))).write(
          MealTemplatesCompanion(
            name: Value(name),
            type: Value(type),
          ),
        );
        await (delete(mealTemplateItems)
              ..where((t) => t.templateId.equals(id)))
            .go();
        templateId = id;
      } else {
        templateId = await into(mealTemplates).insert(
          MealTemplatesCompanion.insert(
            name: name,
            type: type,
          ),
        );
      }
      for (final entry in items) {
        await into(mealTemplateItems).insert(
          MealTemplateItemsCompanion.insert(
            templateId: templateId,
            foodId: entry.food.id,
            quantity: Value(entry.quantity),
          ),
        );
      }
      return templateId;
    });
  }

  Future<void> deleteMealTemplate(int id) async {
    await transaction(() async {
      await (delete(mealTemplateItems)..where((t) => t.templateId.equals(id)))
          .go();
      await (delete(mealTemplates)..where((t) => t.id.equals(id))).go();
    });
  }

  // ---------------------------------------------------------------------
  // Objectifs journaliers (alimentation)
  // ---------------------------------------------------------------------

  Future<DailyGoal?> dailyGoalsRow() =>
      (select(dailyGoals)..limit(1)).getSingleOrNull();

  Future<void> setDailyGoals({
    required double calories,
    required double protein,
    required double fat,
    required double carbs,
  }) async {
    final existing = await dailyGoalsRow();
    if (existing == null) {
      await into(dailyGoals).insert(
        DailyGoalsCompanion.insert(
          id: const Value(1),
          calories: Value(calories),
          protein: Value(protein),
          fat: Value(fat),
          carbs: Value(carbs),
        ),
      );
    } else {
      await (update(dailyGoals)..where((t) => t.id.equals(existing.id))).write(
        DailyGoalsCompanion(
          calories: Value(calories),
          protein: Value(protein),
          fat: Value(fat),
          carbs: Value(carbs),
        ),
      );
    }
  }

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'suivi.db'));
      return NativeDatabase.createInBackground(file);
    });
  }
}