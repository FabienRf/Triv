import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:suivi/app.dart';
import 'package:suivi/blocks/block_page.dart';
import 'package:suivi/blocks/sleep/sleep_block_page.dart';
import 'package:suivi/blocks/sleep/sleep_stats.dart';
import 'package:suivi/blocks/weight/weight_block_page.dart';
import 'package:suivi/core/models/period.dart';
import 'package:suivi/core/theme/app_colors.dart';
import 'package:suivi/core/theme/app_theme.dart';
import 'package:suivi/data/database/app_database.dart';
import 'package:suivi/widgets/sleep_schedule_chart.dart';
import 'package:suivi/widgets/year_calendar.dart';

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

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(SuiviApp(database: database));
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();
  }

  testWidgets('réglage Apparence : le toggle applique et persiste le thème', (
    tester,
  ) async {
    await database.setAccountName('Nadia');

    await pumpApp(tester);

    final rootCtx = tester.element(find.byType(NavigationBar));
    expect(Theme.of(rootCtx).brightness, Brightness.light);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Thème sombre'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Paramètres'))).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('Thème sombre'));
    await tester.pumpAndSettle();

    expect(themeDarkMode.value, isTrue);
    expect(
      Theme.of(tester.element(find.text('Paramètres'))).brightness,
      Brightness.dark,
    );
    expect(await database.getDarkMode(), isTrue);

    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester);
    expect(
      Theme.of(tester.element(find.byType(NavigationBar))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('réglage Apparence : la couleur principale est choisie, appliquée '
      'et persistée', (tester) async {
    await database.setAccountName('Nadia');

    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    final before =
        Theme.of(tester.element(find.text('Paramètres'))).colorScheme.primary;
    expect(before, AppColors.lightPrimary);

    await tester.tap(find.text('Couleur principale'));
    await tester.pumpAndSettle();
    expect(find.text('Par défaut'), findsOneWidget);

    // 3e pastille de la palette (prune).
    await tester.tap(find.byKey(const ValueKey('primary-color-7D5260')));
    await tester.pumpAndSettle();

    final after =
        Theme.of(tester.element(find.text('Paramètres'))).colorScheme.primary;
    expect(after, isNot(before));
    expect(themePrimaryColor.value, const Color(0xFF7D5260));
    // Le ton clair est la couleur choisie, le ton sombre est dérivé (éclairci)
    // pour rester lisible sur le fond du thème sombre.
    expect(AppColors.lightPrimary, const Color(0xFF7D5260));
    expect(AppColors.darkPrimary, isNot(const Color(0xFF7D5260)));
    expect(await database.getPrimaryColor(), '#7D5260');

    // Persistance au relancement.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(AppColors.lightPrimary, const Color(0xFF7D5260));

    // Retour à la couleur d'origine.
    await tester.tap(find.text('Couleur principale'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('primary-color-default')));
    await tester.pumpAndSettle();
    expect(themePrimaryColor.value, isNull);
    expect(await database.getPrimaryColor(), '');
    expect(
      Theme.of(tester.element(find.text('Paramètres'))).colorScheme.primary,
      AppColors.lightPrimary,
    );
  });

  testWidgets('graphique régularité sommeil : présenté dans un bloc de fond', (
    tester,
  ) async {
    final today = dateOnly(DateTime.now());
    for (var i = 0; i < 5; i++) {
      await database.upsertSleepEntry(
        day: today.subtract(Duration(days: i)),
        bedtime: 22 * 60 + 30,
        sleepTime: 23 * 60,
        wakeTime: 7 * 60,
        feeling: 4,
      );
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SleepBlockPage(database: database),
      ),
    );
    await tester.pumpAndSettle();

    // Le planning est dans une carte de fond, comme le graphique principal.
    expect(
      find.descendant(
        of: find.byType(ChartCard),
        matching: find.byType(SleepScheduleChart),
      ),
      findsOneWidget,
    );
    final card = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(ChartCard),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = card.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.surface);
    expect(decoration.borderRadius, BorderRadius.circular(16));
    expect((decoration.border! as Border).top.color, AppColors.outlineVariant);
  });

  testWidgets('statistiques sommeil : moyennes sur les 7 derniers jours', (
    tester,
  ) async {
    await database.setAccountName('Nadia');
    final lastNight = lastCompleteNight(DateTime.now());
    // 7 nuits identiques : coucher 23h00, endormissement 23h30, réveil 7h30,
    // sommeil = 480 min (8 h), ressenti 4/5.
    for (var i = 0; i < 7; i++) {
      await database.upsertSleepEntry(
        day: lastNight.subtract(Duration(days: i)),
        bedtime: 23 * 60,
        sleepTime: 23 * 60 + 30,
        wakeTime: 7 * 60 + 30,
        feeling: 4,
      );
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SleepBlockPage(database: database),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Temps de sommeil'), findsOneWidget);
    expect(find.text('8 h 00'), findsOneWidget);

    expect(find.text('Heure de coucher'), findsOneWidget);
    expect(find.text('23:00'), findsOneWidget);

    expect(find.text('Endormissement'), findsOneWidget);
    expect(find.text('30 min'), findsOneWidget);

    expect(find.text('Ressenti'), findsOneWidget);
    expect(find.text('4,0 / 5'), findsOneWidget);
  });

  testWidgets('graphique régularité sommeil : une ligne par jour sur 7 jours',
      (tester) async {
    await database.setAccountName('Nadia');
    final lastNight = lastCompleteNight(DateTime.now());
    for (var i = 0; i < 7; i++) {
      await database.upsertSleepEntry(
        day: lastNight.subtract(Duration(days: i)),
        bedtime: 23 * 60,
        sleepTime: 0,
        wakeTime: 7 * 60,
        feeling: 4,
      );
    }
    // La nuit en cours (saisie en avance) ne doit pas apparaître sur le planning.
    await database.upsertSleepEntry(
      day: dateOnly(DateTime.now()),
      bedtime: 22 * 60,
      sleepTime: 22 * 60 + 30,
      wakeTime: 6 * 60,
      feeling: 2,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SleepBlockPage(database: database),
      ),
    );
    await tester.pumpAndSettle();

    // Le graphique doit être affiché sous les cartes de statistiques.
    final statsY = tester.getTopLeft(find.text('Ressenti')).dy;
    final chartY = tester.getTopLeft(find.byType(SleepScheduleChart)).dy;
    expect(chartY, greaterThan(statsY));

    // Titre du graphique de régularité.
    expect(find.text('Régularité du sommeil'), findsOneWidget);

    final chart = tester.widget<SleepScheduleChart>(
      find.byType(SleepScheduleChart),
    );
    expect(
      chart.today,
      lastCompleteNight(DateTime.now()),
      reason: 'le planning s\'arrête à la dernière nuit complète',
    );
    expect(chart.entries.length, greaterThanOrEqualTo(8));
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('saisie nuit : changer de date recharge les heures du jour', (
    tester,
  ) async {
    final lastNight = lastCompleteNight(DateTime.now());
    final today = dateOnly(DateTime.now());
    // La veille est saisie (23h00 → 07h00), la nuit en cours ne l'est pas.
    await database.upsertSleepEntry(
      day: lastNight,
      bedtime: 21 * 60,
      sleepTime: 21 * 60 + 15,
      wakeTime: 5 * 60,
      feeling: 5,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SleepForm(
            database: database,
            day: lastNight,
            onSaved: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Coucher : 21:00'), findsOneWidget, reason: 'veille');
    expect(find.text('Réveil : 05:00'), findsOneWidget, reason: 'veille');

    // Passage à la nuit en cours : les valeurs par défaut doivent remplacer
    // celles de la veille, sinon l'enregistrement écraserait cette date.
    await tester.tap(find.textContaining('Nuit du '));
    await tester.pumpAndSettle();
    await tester.tap(find.text('${today.day}').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(
      find.text('Coucher : 21:00'),
      findsNothing,
      reason: 'les heures de la veille ne doivent pas rester',
    );
    expect(find.text('Coucher : 23:00'), findsOneWidget, reason: 'défauts');
    expect(find.text('Endormissement : 23:15'), findsOneWidget, reason: 'défauts');
    expect(find.text('Réveil : 07:00'), findsOneWidget, reason: 'défauts');

    // L'enregistrement doit porter sur la date choisie, pas sur celle d'origine.
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    final savedToday = await database.getSleepEntryForDay(today);
    final keptNight = await database.getSleepEntryForDay(lastNight);
    expect(savedToday, isNotNull, reason: 'nuit en cours enregistrée');
    expect(savedToday!.bedtime, 23 * 60);
    expect(keptNight!.bedtime, 21 * 60, reason: 'veille intacte');
  });

  test('graphique régularité : 5 graduations « Xh » sur la fenêtre', () {
    // Coucher le plus tôt 23:15 → axe gauche 22h ; réveil le plus tard 7:30.
    // Les graduations sont posées sur des heures pleines : l'axe couvre
    // 22h → 10h (pas de 3 h), donc la dernière graduation tombe sur 10h et
    // non plus sur un 8h30 arrondi en 9h. L'étiquette annonce désormais
    // exactement l'heure qu'elle surmonte.
    final ticks = SleepScheduleChart.ticksFor(minBed: 23 * 60 + 15, maxWake: 7 * 60 + 30);
    expect(ticks.length, 5);
    expect(ticks.first, '22h');
    expect(ticks.last, '10h');
    expect(ticks.every((t) => RegExp(r'^\d{1,2}h$').hasMatch(t)), isTrue);
  });

  test('graphique régularité : graduations sur des heures pleines', () {
    // Toutes les heures de coucher possibles doivent produire des
    // graduations exactes : plus d'écart entre l'heure annoncée et la
    // position réelle du point de données sur le graphique.
    for (var bed = 20 * 60; bed <= 24 * 60; bed += 15) {
      for (var wake = 5 * 60; wake <= 9 * 60; wake += 15) {
        final ticks = SleepScheduleChart.ticksFor(minBed: bed, maxWake: wake);
        expect(ticks.length, 5);
        for (final t in ticks) {
          final hour = int.tryParse(t.substring(0, t.length - 1));
          expect(hour, isNotNull, reason: 'graduation $t non entière');
        }
      }
    }
  });

  test('graphique régularité : graduations et points sur la même échelle', () {
    // L'heure annoncée par une graduation doit se trouver exactement à la
    // position de cette graduation : c'est ce qui garantit que le point
    // « coucher 23 h » tombe bien sous l'étiquette « 23h ».
    const minBed = 21 * 60;
    const maxWake = 7 * 60;
    final ticks = SleepScheduleChart.ticksFor(minBed: minBed, maxWake: maxWake);
    expect(ticks, ['20h', '23h', '2h', '5h', '8h']);
    for (var i = 0; i < ticks.length; i++) {
      final hour = int.parse(ticks[i].substring(0, ticks[i].length - 1));
      final ratio = SleepScheduleChart.axisRatio(
        minutes: hour * 60,
        minBed: minBed,
        maxWake: maxWake,
      );
      expect(
        ratio,
        closeTo(i / (ticks.length - 1), 0.0001),
        reason: 'graduation mal positionnée : ${ticks[i]}',
      );
    }
  });
  test('graphique régularité : une nuit 21 h → 7 h est dans la fenêtre', () {
    // Le bug : la fenêtre partait de 0 h quand le coucher le plus tôt était
    // après minuit ; une nuit 21 h → 7 h tombait hors de la fenêtre et se
    // retrouvait plaquée à droite (« 8 h - 11 h »).
    final ticks = SleepScheduleChart.ticksFor(minBed: 21 * 60, maxWake: 7 * 60);
    expect(ticks.length, 5);
    expect(ticks.first, '20h');
    expect(ticks.last, '8h');
  });

  testWidgets('calendrier sommeil : un jour renseigné reçoit sa couleur', (
    tester,
  ) async {
    await database.setAccountName('Nadia');
    final today = dateOnly(DateTime.now());
    // 23h00 -> 7h00 = 8h de sommeil -> sleepGreenLight (rouleau 8-9 h)
    await database.upsertSleepEntry(
      day: today,
      bedtime: 22 * 60,
      sleepTime: 23 * 60,
      wakeTime: 7 * 60,
      feeling: 4,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SleepBlockPage(database: database),
      ),
    );
    await tester.pumpAndSettle();

    final containers = tester.widgetList<Container>(
      find.descendant(
        of: find.byType(YearCalendar),
        matching: find.byType(Container),
      ),
    );
    final colors = containers
        .map((c) => (c.decoration as BoxDecoration?)?.color)
        .toSet();
    expect(
      colors,
      contains(AppColors.sleepGreenLight),
      reason: 'Un sommeil de 8 h doit colorer son jour en vert clair',
    );
  });

  testWidgets('YearCalendar : la couleur résiste au décalage horaire (DST)', (
    tester,
  ) async {
    // Le jour peut être fourni avec une heure décalée (DST) ; il doit être
    // normalisé à minuit avant la consultation de dayColor.
    final utilisations = <DateTime>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: YearCalendar(
            year: 2026,
            dayColor: (d) {
              utilisations.add(d);
              return d == DateTime(2026, 9, 19) ? AppColors.sleepGreen : null;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(utilisations, isNotEmpty);
    for (final d in utilisations) {
      expect(
        d.hour,
        0,
        reason: 'dayColor doit recevoir un jour normalisé à minuit',
      );
    }
    expect(utilisations, contains(DateTime(2026, 9, 19)));
  });

  testWidgets('calendrier sommeil : les jours vides restent gris neutres', (
    tester,
  ) async {
    await database.setAccountName('Nadia');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SleepBlockPage(database: database),
      ),
    );
    await tester.pumpAndSettle();

    final containers = tester.widgetList<Container>(
      find.descendant(
        of: find.byType(YearCalendar),
        matching: find.byType(Container),
      ),
    );
    final greys = containers
        .map((c) => (c.decoration as BoxDecoration?)?.color)
        .where((c) => c == AppColors.surfaceContainerHighest)
        .length;
    expect(containers.length, greaterThan(0));
    expect(
      greys,
      greaterThan(0),
      reason: 'Les cellules vides restent des carrés gris neutres',
    );
  });

  testWidgets('Poids : le graphique montre toutes les pesées de la période', (
    tester,
  ) async {
    final today = dateOnly(DateTime.now());
    for (var i = 0; i < 9; i++) {
      await database.upsertWeightEntry(
        day: today.subtract(Duration(days: 8 - i)),
        weightKg: 77 + i * 0.2,
      );
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: WeightBlockPage(database: database),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<LineChart>(find.byType(LineChart));
    final data = chart.data;
    final spots = data.lineBarsData.first.spots;
    expect(spots.length, 9, reason: 'toutes les pesées de la période sont tracées');
    expect(
      spots.last.y,
      closeTo(77 + 8 * 0.2, 0.001),
      reason: 'le dernier point est la pesée la plus récente',
    );
    expect(
      [for (final s in spots) s.x],
      [for (var i = 0; i < 9; i++) i.toDouble()],
      reason: 'les abscisses sont calées sur les dates réelles',
    );
    expect(
      _weightLabels(data.minY, data.maxY, data.gridData.horizontalInterval!),
      everyElement(
        inInclusiveRange(data.minY, data.maxY),
      ),
      reason: "aucune graduation hors de l'axe",
    );
    expect(
      (data.maxY - data.minY) / data.gridData.horizontalInterval!,
      lessThanOrEqualTo(4.001),
      reason: "l'axe des poids affiche au plus 5 graduations",
    );
  });

  testWidgets('Poids : un écart important ne multiplie pas les graduations', (
    tester,
  ) async {
    final today = dateOnly(DateTime.now());
    await database.upsertWeightEntry(day: today, weightKg: 77);
    await database.upsertWeightEntry(
      day: today.subtract(const Duration(days: 1)),
      weightKg: 92,
    );
    await database.upsertWeightEntry(
      day: today.subtract(const Duration(days: 2)),
      weightKg: 75,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: WeightBlockPage(database: database),
      ),
    );
    await tester.pumpAndSettle();

    final data = tester.widget<LineChart>(find.byType(LineChart)).data;
    final step = data.gridData.horizontalInterval!;
    expect(step, 5, reason: 'pas de 5 kg entre 75 et 92');
    expect(
      _weightLabels(data.minY, data.maxY, step),
      [75.0, 80.0, 85.0, 90.0, 95.0],
      reason: '5 graduations, à espacement régulier malgré le pic à 92 kg',
    );
  });
}

/// Graduations dessinées sur l'axe : les bornes de l'axe étant alignées sur le
/// pas, ce sont exactement les multiples du pas comprises entre les deux.
List<double> _weightLabels(double minY, double maxY, double step) {
  final count = ((maxY - minY) / step).round() + 1;
  return [for (var i = 0; i < count; i++) minY + i * step];
}
