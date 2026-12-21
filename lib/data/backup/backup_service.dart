import 'dart:convert';

import '../../l10n/app_localizations.dart';
import '../database/app_database.dart';

/// Import / export JSON complet des données locales.
class BackupService {
  const BackupService(this._database);

  final AppDatabase _database;

  /// Message d'erreur localisé pour une [FormatException] levée par
  /// [importBackup] (le message brut porte un code machine).
  static String importErrorMessage(FormatException e, AppLocalizations l10n) {
    final code = e.message;
    if (code == 'invalid_app') return l10n.backupInvalidApp;
    final key = code.startsWith('invalid_key:')
        ? code.substring('invalid_key:'.length)
        : code;
    return l10n.backupInvalidKey(key);
  }

  /// Sérialise l'intégralité des tables en `Map<String, dynamic>`.
  Future<Map<String, dynamic>> exportJson() async {
    return {
      'app': 'suivi',
      'format': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'account': [
        for (final row in await _database.select(_database.account).get())
          row.toJson(),
      ],
      'sleep_entries': [
        for (final row in await _database.select(_database.sleepEntries).get())
          row.toJson(),
      ],
      'weight_entries': [
        for (final row in await _database.select(_database.weightEntries).get())
          row.toJson(),
      ],
      'weight_goal': [
        for (final row in await _database.select(_database.weightGoal).get())
          row.toJson(),
      ],
      'foods': [
        for (final row in await _database.select(_database.foods).get())
          row.toJson(),
      ],
      'meals': [
        for (final row in await _database.select(_database.meals).get())
          row.toJson(),
      ],
      'meal_items': [
        for (final row in await _database.select(_database.mealItems).get())
          row.toJson(),
      ],
      'daily_goals': [
        for (final row in await _database.select(_database.dailyGoals).get())
          row.toJson(),
      ],
      'meal_templates': [
        for (final row in await _database.select(_database.mealTemplates).get())
          row.toJson(),
      ],
      'meal_template_items': [
        for (final row
            in await _database.select(_database.mealTemplateItems).get())
          row.toJson(),
      ],
      'hydration_entries': [
        for (final row
            in await _database.select(_database.hydrationEntries).get())
          row.toJson(),
      ],
      'food_photos': [
        for (final row in await _database.select(_database.foodPhotos).get())
          row.toJson(),
      ],
    };
  }

  static String encodeJson(Map<String, dynamic> data) =>
      const JsonEncoder.withIndent('  ').convert(data);

  /// Valide puis restaure les données d'un backup JSON.
  ///
  /// Lance [FormatException] si la structure est invalide.
  Future<void> importBackup(Map<String, dynamic> json) async {
    _validate(json);

    await _database.transaction(() async {
      await _database.delete(_database.sleepEntries).go();
      await _database.delete(_database.weightEntries).go();
      await _database.delete(_database.weightGoal).go();
      await _database.delete(_database.hydrationEntries).go();
      await _database.delete(_database.foodPhotos).go();
      await _database.delete(_database.mealTemplateItems).go();
      await _database.delete(_database.mealTemplates).go();
      await _database.delete(_database.mealItems).go();
      await _database.delete(_database.meals).go();
      await _database.delete(_database.dailyGoals).go();
      await _database.delete(_database.foods).go();
      await _database.delete(_database.account).go();

      for (final row in json['account'] as List) {
        final data = row as Map<String, dynamic>;
        // Une sauvegarde produite avant l'ajout des colonnes de préférences
        // reste importable avec leurs valeurs par défaut.
        data.putIfAbsent('primaryColor', () => '');
        data.putIfAbsent('blockConfig', () => '');
        data.putIfAbsent('hydrationGoalMl', () => 2000);
        data.putIfAbsent('autoBackupEnabled', () => false);
        data.putIfAbsent('lastAutoBackupAt', () => '');
        await _database
            .into(_database.account)
            .insert(AccountData.fromJson(data).toCompanion(true));
      }
      for (final row in json['sleep_entries'] as List) {
        await _database
            .into(_database.sleepEntries)
            .insert(SleepEntry.fromJson(row as Map<String, dynamic>).toCompanion(true));
      }
      for (final row in json['weight_entries'] as List) {
        await _database
            .into(_database.weightEntries)
            .insert(WeightEntry.fromJson(row as Map<String, dynamic>).toCompanion(true));
      }
      for (final row in json['weight_goal'] as List) {
        await _database
            .into(_database.weightGoal)
            .insert(WeightGoalData.fromJson(row as Map<String, dynamic>).toCompanion(true));
      }
      for (final row in json['foods'] as List) {
        await _database
            .into(_database.foods)
            .insert(Food.fromJson(row as Map<String, dynamic>).toCompanion(true));
      }
      for (final row in json['daily_goals'] as List) {
        await _database
            .into(_database.dailyGoals)
            .insert(DailyGoal.fromJson(row as Map<String, dynamic>).toCompanion(true));
      }
      for (final row in json['meals'] as List) {
        await _database
            .into(_database.meals)
            .insert(Meal.fromJson(row as Map<String, dynamic>).toCompanion(true));
      }
      for (final row in json['meal_items'] as List) {
        await _database
            .into(_database.mealItems)
            .insert(MealItem.fromJson(row as Map<String, dynamic>).toCompanion(true));
      }
      for (final row in (json['meal_templates'] as List?) ?? const []) {
        await _database
            .into(_database.mealTemplates)
            .insert(MealTemplate.fromJson(row as Map<String, dynamic>).toCompanion(true));
      }
      for (final row in (json['meal_template_items'] as List?) ?? const []) {
        await _database
            .into(_database.mealTemplateItems)
            .insert(MealTemplateItem.fromJson(row as Map<String, dynamic>).toCompanion(true));
      }
      for (final row in (json['hydration_entries'] as List?) ?? const []) {
        await _database
            .into(_database.hydrationEntries)
            .insert(HydrationEntry.fromJson(row as Map<String, dynamic>).toCompanion(true));
      }
      for (final row in (json['food_photos'] as List?) ?? const []) {
        await _database
            .into(_database.foodPhotos)
            .insert(FoodPhoto.fromJson(row as Map<String, dynamic>).toCompanion(true));
      }
    });
  }

  void _validate(Map<String, dynamic> json) {
    if (json['app'] != 'suivi') {
      throw const FormatException('invalid_app');
    }
    if (json['format'] != 1) {
      throw const FormatException('invalid_key:format');
    }
    const requiredKeys = [
      'account',
      'sleep_entries',
      'weight_entries',
      'weight_goal',
      'foods',
      'meals',
      'meal_items',
      'daily_goals',
    ];
    for (final key in requiredKeys) {
      if (json[key] is! List) {
        throw FormatException('invalid_key:$key');
      }
    }
  }
}