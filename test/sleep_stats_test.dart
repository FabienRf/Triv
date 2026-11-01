import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:suivi/blocks/sleep/sleep_stats.dart';
import 'package:suivi/core/models/period.dart';
import 'package:suivi/data/database/app_database.dart';

void main() {
  late AppDatabase database;
  late DateTime today;
  late DateTime lastNight;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    today = dateOnly(DateTime(2026, 9, 28));
    lastNight = lastCompleteNight(today);
  });

  tearDown(() => database.close());

  /// Nuit rattachée au jour du réveil.
  Future<SleepEntry> night(
    DateTime day, {
    required int bedtime,
    required int sleepTime,
    required int wakeTime,
    int feeling = 4,
  }) async {
    await database.upsertSleepEntry(
      day: day,
      bedtime: bedtime,
      sleepTime: sleepTime,
      wakeTime: wakeTime,
      feeling: feeling,
    );
    return (await database.sleepEntriesBetween(day, day)).single;
  }

  group('averageClockMinutes', () {
    test('des couchers avant minuit ne changent pas', () {
      // 22:00 et 23:00 -> 22:30, la moyenne arithmétique donnerait la même
      // valeur, il n'y a rien à corriger.
      expect(averageClockMinutes([22 * 60, 23 * 60]), 22 * 60 + 30);
    });

    test('un coucher après minuit ne casse pas la moyenne', () {
      // 23:00 et 00:30 : la moyenne naïve donnerait 11:45, absurde.
      final result = averageClockMinutes([23 * 60, 30]);
      expect(result, 23 * 60 + 45);
      expect(result, isNot(11 * 60 + 45));
    });

    test('une moyenne qui bascule sur minuit est rendue sur l\'horloge', () {
      // 23:50 et 00:10 -> 00:00 pile.
      expect(averageClockMinutes([23 * 60 + 50, 10]), 0);
    });

    test('des couchers très dispersés autour de minuit restent cohérents', () {
      // 20:00, 23:30, 01:15, 22:45 : la moyenne doit rester de nuit, jamais
      // dans l'après-midi.
      final result = averageClockMinutes([20 * 60, 23 * 60 + 30, 75, 22 * 60 + 45]);
      expect(result, greaterThan(20 * 60));
      expect(result, lessThan(24 * 60));
    });

    test('une liste vide renvoie 0', () {
      expect(averageClockMinutes(const <int>[]), 0);
    });
  });

  group('fallAsleepMinutes', () {
    test('le temps passé au lit se mesure sur la durée, pas sur l\'horloge', () {
      SleepEntry at(int bed, int sleep) => SleepEntry(
            id: 1,
            day: DateTime(2026, 9, 27),
            bedtime: bed,
            sleepTime: sleep,
            wakeTime: 7 * 60,
            feeling: 3,
          );

      // Couché à 23h10, endormi à 23h30 : 20 min.
      expect(fallAsleepMinutes(at(23 * 60 + 10, 23 * 60 + 30)), 20);
      // Couché après minuit : 00h10 -> 00h50, toujours 40 min et non -1400.
      expect(fallAsleepMinutes(at(10, 50)), 40);
    });
  });

  group('sleepDurationMinutes', () {
    test('un réveil le lendemain compte les minutes de la nuit', () {
      final e = SleepEntry(
        id: 1,
        day: DateTime(2026, 9, 28),
        bedtime: 23 * 60,
        sleepTime: 23 * 60 + 30,
        wakeTime: 7 * 60 + 30,
        feeling: 4,
      );
      expect(sleepDurationMinutes(e), 8 * 60);
    });

    test('un coucher après minuit est replié sur 24 h', () {
      final e = SleepEntry(
        id: 1,
        day: DateTime(2026, 9, 28),
        bedtime: 1 * 60,
        sleepTime: 2 * 60,
        wakeTime: 1 * 60,
        feeling: 4,
      );
      expect(sleepDurationMinutes(e), 23 * 60);
    });
  });

  group('fallAsleepMinutes', () {
    test('endormissement dans la nuit', () {
      final e = SleepEntry(
        id: 1,
        day: DateTime(2026, 9, 28),
        bedtime: 23 * 60,
        sleepTime: 30,
        wakeTime: 7 * 60,
        feeling: 4,
      );
      expect(fallAsleepMinutes(e), 90, reason: '23h00 → 00h30');
    });
  });

  group('sleepAverages7d', () {
    test('l\'heure de coucher moyenne est juste si une nuit passe minuit',
        () async {
      // Trois nuits, dont une couchée après minuit : 23:00, 23:30 puis 00:15.
      // Sur l'axe de nuit : 23:00 = -60, 23:30 = -30, 00:15 = +15, moyenne 23:35.
      // La moyenne naïve vaudrait 15:15.
      await night(
        lastNight.subtract(const Duration(days: 2)),
        bedtime: 23 * 60,
        sleepTime: 23 * 60 + 15,
        wakeTime: 7 * 60,
      );
      await night(
        lastNight.subtract(const Duration(days: 1)),
        bedtime: 23 * 60 + 30,
        sleepTime: 23 * 60 + 45,
        wakeTime: 7 * 60 + 15,
      );
      await night(lastNight, bedtime: 15, sleepTime: 20, wakeTime: 8 * 60);

      final avg = sleepAverages7d(
        await database.sleepEntriesBetween(
          lastNight.subtract(const Duration(days: 6)),
          lastNight,
        ),
        through: lastNight,
      )!;

      expect(avg.bedtime, 23 * 60 + 35, reason: 'moyenne autour de minuit');
      // La durée, elle, reste une durée : 7h45, 7h30 et 7h40 -> 7h38.
      expect(avg.durationHours, closeTo((465 + 450 + 460) / 3 / 60, 0.01));
    });

    test('aucune nuit sur la fenêtre : null', () async {
      await night(
        lastNight.subtract(const Duration(days: 7)),
        bedtime: 23 * 60,
        sleepTime: 23 * 60,
        wakeTime: 7 * 60,
      );

      final avg = sleepAverages7d(
        await database.sleepEntriesBetween(
          lastNight.subtract(const Duration(days: 6)),
          lastNight,
        ),
        through: lastNight,
      );

      expect(avg, isNull, reason: 'une nuit hors fenêtre ne compte pas');
    });

    test('fenêtre vide : null', () async {
      final avg = sleepAverages7d(const [], through: lastNight);
      expect(avg, isNull);
    });

    test('la nuit en cours n\'entre pas dans la moyenne', () async {
      final done = await night(
        lastNight,
        bedtime: 23 * 60,
        sleepTime: 23 * 60 + 30,
        wakeTime: 7 * 60 + 30,
        feeling: 4,
      );
      // Nuit du jour : saisie en avance, elle ne doit pas peser sur la moyenne.
      await night(
        today,
        bedtime: 22 * 60,
        sleepTime: 22 * 60 + 30,
        wakeTime: 5 * 60,
        feeling: 1,
      );

      final avg = sleepAverages7d(
        await database.sleepEntriesBetween(
          lastNight.subtract(const Duration(days: 6)),
          lastNight,
        ),
        through: lastNight,
      )!;

      expect(avg.nights, 1);
      expect(avg.durationMinutes, sleepDurationMinutes(done));
      expect(avg.feeling, 4);
    });

    test('une seule nuit : les moyennes valent cette nuit', () async {
      final e = await night(
        lastNight,
        bedtime: 22 * 60 + 40,
        sleepTime: 23 * 60 + 10,
        wakeTime: 7 * 60,
        feeling: 5,
      );

      final avg = sleepAverages7d([e], through: lastNight)!;

      expect(avg.nights, 1);
      expect(avg.hasData, isTrue);
      expect(avg.durationMinutes, sleepDurationMinutes(e));
      expect(avg.durationHours, closeTo(7.833, 0.01));
      expect(avg.bedtime, 22 * 60 + 40);
      expect(avg.fallAsleep, 30);
      expect(avg.feeling, 5);
    });

    test('moyennes sur les 7 dernières nuits', () async {
      // 3 nuits identiques (8 h) puis une 4e plus courte (6 h) : moyenne 7 h 30.
      for (var i = 0; i < 3; i++) {
        await night(
          lastNight.subtract(Duration(days: i)),
          bedtime: 23 * 60,
          sleepTime: 23 * 60 + 30,
          wakeTime: 7 * 60 + 30,
          feeling: 4,
        );
      }
      await night(
        lastNight.subtract(const Duration(days: 3)),
        bedtime: 22 * 60,
        sleepTime: 22 * 60 + 30,
        wakeTime: 4 * 60 + 30,
        feeling: 2,
      );

      final avg = sleepAverages7d(
        await database.sleepEntriesBetween(
          lastNight.subtract(const Duration(days: 6)),
          lastNight,
        ),
        through: lastNight,
      )!;

      expect(avg.nights, 4);
      expect(avg.durationMinutes, 7 * 60 + 30);
      expect(avg.durationHours, closeTo(7.5, 0.01));
      expect(avg.bedtime, ((23 * 60) * 3 + 22 * 60) ~/ 4);
      expect(avg.fallAsleep, 30);
      expect(avg.feeling, closeTo(3.5, 0.01));
    });

    test('une fenêtre à cheval sur minuit est comptée', () async {
      final e = await night(
        lastNight,
        bedtime: 23 * 60,
        sleepTime: 0,
        wakeTime: 7 * 60,
        feeling: 4,
      );

      final avg = sleepAverages7d([e], through: lastNight)!;
      expect(avg.durationMinutes, 7 * 60);
    });
  });

  group('lastCompleteNight', () {
    test('retire un jour et normalise sur minuit', () {
      expect(lastCompleteNight(DateTime(2026, 9, 28, 7, 12)),
          DateTime(2026, 9, 27));
      expect(lastCompleteNight(DateTime(2026, 9, 28, 23, 59)),
          DateTime(2026, 9, 27));
      expect(lastCompleteNight(DateTime(2026, 1, 1, 0, 5)), DateTime(2025, 12, 31));
    });
  });
}
