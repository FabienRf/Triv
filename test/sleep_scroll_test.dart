import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:suivi/blocks/sleep/sleep_block_page.dart';
import 'package:suivi/blocks/sleep/sleep_stats.dart';
import 'package:suivi/core/theme/app_theme.dart';
import 'package:suivi/data/database/app_database.dart';
import 'package:suivi/widgets/sleep_schedule_chart.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  testWidgets('bloc sommeil : le planning reste atteignable sur petit ecran',
      (tester) async {
    // Petit ecran : le calendrier annuel, les statistiques et le graphique de
    // regularite ne tiennent pas dans la fenetre.
    tester.view.physicalSize = const Size(320, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final lastNight = lastCompleteNight(DateTime.now());
    await database.upsertSleepEntry(
      day: lastNight,
      bedtime: 23 * 60,
      sleepTime: 23 * 60 + 15,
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

    final chart = find.byType(SleepScheduleChart);
    expect(chart, findsOneWidget);

    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final before = tester.getRect(chart);
    expect(
      before.top >= screen.height,
      isTrue,
      reason: 'le planning est trop bas pour etre visible sans defiler '
          '(rect=$before, ecran=$screen.height)',
    );

    // La page doit defiler pour amener le graphique a l'ecran.
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();

    final after = tester.getRect(chart);
    expect(
      after.top,
      lessThan(before.top),
      reason: 'le defilement doit amener le planning vers le haut',
    );
    expect(
      after.top < screen.height,
      isTrue,
      reason: 'le planning doit etre visible apres defilement',
    );
  });
}
