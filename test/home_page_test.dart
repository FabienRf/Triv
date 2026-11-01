import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:suivi/core/models/period.dart';
import 'package:suivi/core/theme/app_colors.dart';
import 'package:suivi/core/utils/formats.dart';
import 'package:suivi/core/theme/app_theme.dart';
import 'package:suivi/data/database/app_database.dart';
import 'package:suivi/screens/home_page.dart';

void main() {
  late AppDatabase database;
  late DateTime today;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    today = dateOnly(DateTime.now());
    themeDarkMode.value = false;
    themePrimaryColor.value = null;
  });

  tearDown(() async {
    await database.close();
    themeDarkMode.value = false;
    themePrimaryColor.value = null;
  });

  Future<void> pumpMenu(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomePage(database: database),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Titre d'une tuile du Menu : la barre basse porte le même libellé, on
  /// cible la tuile par sa clé.
  Finder tileTitle(String tileKey, String title) => find.descendant(
        of: find.byKey(Key(tileKey)),
        matching: find.text(title),
      );

  Future<void> addNight(
    DateTime day, {
    required int bedtime,
    required int sleepTime,
    required int wakeTime,
    int feeling = 4,
  }) {
    return database.upsertSleepEntry(
      day: day,
      bedtime: bedtime,
      sleepTime: sleepTime,
      wakeTime: wakeTime,
      feeling: feeling,
    );
  }

  group('page Menu', () {
    testWidgets('affiche le prénom, la date et les trois tuiles', (
      tester,
    ) async {
      await database.setAccountName('Nadia');
      await addNight(
        today,
        bedtime: 23 * 60,
        sleepTime: 23 * 60 + 30,
        wakeTime: 7 * 60,
      );

      await pumpMenu(tester);

      expect(find.text('Bonjour,'), findsOneWidget);
      expect(find.text('Nadia'), findsOneWidget);
      expect(find.textContaining(monthNames[today.month - 1]), findsOneWidget);
      expect(tileTitle('menuTileSleep', 'Sommeil'), findsOneWidget);
      expect(tileTitle('menuTileWeight', 'Poids'), findsOneWidget);
      expect(tileTitle('menuTileNutrition', 'Nutrition'), findsOneWidget);
      expect(find.text('Aujourd’hui'), findsNothing, reason: 'titre supprimé');
    });

    testWidgets('sommeil : la moyenne 7 nuits apparaît quand il y a des données', (
      tester,
    ) async {
      for (var i = 0; i < 3; i++) {
        await addNight(
          today.subtract(Duration(days: i)),
          bedtime: 23 * 60,
          sleepTime: 23 * 60 + 30,
          wakeTime: 7 * 60 + 30,
        );
      }

      await pumpMenu(tester);

      expect(find.text('Moy. 7 nuits'), findsOneWidget);
      expect(find.text('8 h 00'), findsWidgets);
      expect(find.text('23:00'), findsOneWidget);
    });

    testWidgets('sommeil : aucune moyenne affichée sans nuit sur la fenêtre', (
      tester,
    ) async {
      await addNight(
        today.subtract(const Duration(days: 10)),
        bedtime: 23 * 60,
        sleepTime: 23 * 60 + 30,
        wakeTime: 7 * 60,
      );

      await pumpMenu(tester);

      expect(find.text('Moy. 7 nuits'), findsNothing);
      expect(find.text('Non saisi'), findsOneWidget);
    });

    testWidgets('poids : jauge, reste et écart depuis la pesée précédente', (
      tester,
    ) async {
      await database.setWeightGoal(
        startDate: today,
        startingWeight: 85,
        targetWeight: 80,
      );
      await database.upsertWeightEntry(
        day: today,
        weightKg: 82.5,
      );
      await database.upsertWeightEntry(
        day: today.subtract(const Duration(days: 3)),
        weightKg: 83,
      );

      await pumpMenu(tester);

      expect(find.text('82,5 kg'), findsOneWidget);
      expect(find.text('Encore 2,5 kg'), findsOneWidget);
      expect(find.text('-0,5 kg · ${formatDayMonth(today.subtract(const Duration(days: 3)))}'),
          findsOneWidget);
      expect(
        find.byType(LinearProgressIndicator),
        findsOneWidget,
        reason: 'une seule jauge (pas d\'objectif de poids ailleurs)',
      );
    });

    testWidgets('poids : sans pesée, la tuile invite à en créer une', (
      tester,
    ) async {
      await pumpMenu(tester);

      expect(find.text('Aucune pesée'), findsOneWidget);
      expect(find.text('Ajouter un objectif'), findsOneWidget);
    });

    testWidgets('nutrition : calories restantes et nombre de repas', (
      tester,
    ) async {
      await database.saveMeal(
        day: today,
        type: 'dejeuner',
        time: '12:30',
        items: const [],
      );
      await database.setDailyGoals(
        calories: 2000,
        protein: 100,
        fat: 60,
        carbs: 220,
      );

      await pumpMenu(tester);

      expect(find.text('1 repas'), findsOneWidget);
      expect(find.text('2000 kcal restantes'), findsOneWidget);
    });

    testWidgets('nutrition : journée vide', (tester) async {
      await pumpMenu(tester);

      expect(find.text('Aucun repas saisi'), findsOneWidget);
    });

    testWidgets('sommeil : la tuile affiche la dernière nuit, pas celle du jour', (
      tester,
    ) async {
      // Nuit du 27/09 (dernière complète) : 8 h, ressentie 5/5.
      await addNight(
        today.subtract(const Duration(days: 1)),
        bedtime: 23 * 60,
        sleepTime: 23 * 60 + 30,
        wakeTime: 7 * 60 + 30,
        feeling: 5,
      );
      // Nuit du 28/09 (en cours, saisie en avance) : 2 h, ressentie 1/5.
      await addNight(
        today,
        bedtime: 22 * 60,
        sleepTime: 22 * 60 + 30,
        wakeTime: 24 * 60 + 30,
        feeling: 1,
      );

      await pumpMenu(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('menuTileSleep')),
          matching: find.text('8 h 00 · Ressenti 5/5'),
        ),
        findsOneWidget,
      );
      expect(find.text('2 h 30 · Ressenti 1/5'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('menuTileSleep')),
          matching: find.text('8 h 00'),
        ),
        findsOneWidget,
        reason: 'la moyenne 7 nuits, ici égale à la seule nuit saisie',
      );
    });

    testWidgets('sommeil : une saisie du jour seul ne s\'affiche pas', (
      tester,
    ) async {
      await addNight(
        today,
        bedtime: 22 * 60,
        sleepTime: 22 * 60 + 30,
        wakeTime: 5 * 60,
        feeling: 2,
      );

      await pumpMenu(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('menuTileSleep')),
          matching: find.text('Non saisi'),
        ),
        findsOneWidget,
      );
      expect(find.text('Moy. 7 nuits'), findsNothing);
    });

    testWidgets('le bouton d\'ajout du sommeil ouvre la feuille de saisie', (
      tester,
    ) async {
      await pumpMenu(tester);

      await tester.tap(find.byTooltip('Nouvelle nuit'));
      await tester.pumpAndSettle();

      expect(find.text('Nouvelle nuit'), findsOneWidget, reason: 'titre de la feuille');
      expect(
        find.text('Menu'),
        findsOneWidget,
        reason: 'reste sur l\'onglet Menu',
      );
    });

    testWidgets('la tuile ouvre le bloc correspondant', (tester) async {
      await pumpMenu(tester);

      await tester.tap(tileTitle('menuTileNutrition', 'Nutrition'));
      await tester.pumpAndSettle();

      expect(find.text('Repas du jour'), findsWidgets, reason: 'bloc Nutrition');
      expect(find.text('Moy. 7 nuits'), findsNothing, reason: 'plus de tuile Menu');
    });
  });
}
