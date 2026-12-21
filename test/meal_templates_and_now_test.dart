import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:suivi/core/theme/app_colors.dart';
import 'package:suivi/core/theme/app_theme.dart';
import 'package:suivi/data/backup/backup_service.dart';
import 'package:suivi/data/database/app_database.dart';
import 'package:suivi/l10n/app_localizations.dart';
import 'package:suivi/screens/home_page.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    themeDarkMode.value = false;
    themePrimaryColor.value = null;
  });

  tearDown(() async {
    await database.close();
    themeDarkMode.value = false;
    themePrimaryColor.value = null;
  });

  group('Mes repas (modèles réutilisables)', () {
    test('création, lecture, mise à jour, suppression et backup', () async {
      final oats = await database.addFood(
        name: 'Oats',
        calories: 380,
        protein: 13,
        fat: 7,
        carbs: 67,
      );
      final milk = await database.addFood(
        name: 'Milk',
        calories: 46,
        protein: 3.3,
        fat: 1.6,
        carbs: 4.8,
      );

      final tplId = await database.saveMealTemplate(
        name: 'Petit-déj habituel',
        type: 'breakfast',
        items: [
          (food: oats, quantity: 0.8),
          (food: milk, quantity: 2.0),
        ],
      );

      var all = await database.allMealTemplatesDetailed();
      expect(all, hasLength(1));
      expect(all.first.template.name, 'Petit-déj habituel');
      expect(all.first.items, hasLength(2));
      expect(all.first.kcal, closeTo(380 * 0.8 + 46 * 2.0, 0.001));

      // Mise à jour du modèle
      await database.saveMealTemplate(
        id: tplId,
        name: 'Petit-déj protéiné',
        type: 'breakfast',
        items: [(food: oats, quantity: 1.0)],
      );
      all = await database.allMealTemplatesDetailed();
      expect(all.first.template.name, 'Petit-déj protéiné');
      expect(all.first.items, hasLength(1));

      // Export & réimport JSON
      final exported = await BackupService(database).exportJson();
      await database.deleteMealTemplate(tplId);
      expect(await database.allMealTemplatesDetailed(), isEmpty);

      await BackupService(database).importBackup(exported);
      all = await database.allMealTemplatesDetailed();
      expect(all, hasLength(1));
      expect(all.first.template.name, 'Petit-déj protéiné');
    });
  });

  group('Bouton Maintenant dans le menu global', () {
    testWidgets('ouvre Nouvelle nuit prérempli sans enregistrer avant validation',
        (tester) async {
      await database.setAccountName('Nadia');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: HomePage(database: database),
        ),
      );
      await tester.pumpAndSettle();

      final nowButton = find.byKey(const Key('menuSleepNowButton'));
      expect(nowButton, findsOneWidget);

      await tester.tap(nowButton);
      await tester.pumpAndSettle();

      // Le formulaire « Nouvelle nuit » s'ouvre, mais rien n'est encore enregistré.
      expect(find.text('Nouvelle nuit'), findsOneWidget);
      expect(await database.select(database.sleepEntries).get(), isEmpty);

      // Une fois validé avec Enregistrer, l'entrée est persistée.
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();

      expect(await database.select(database.sleepEntries).get(), hasLength(1));
    });
  });
}
