import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:suivi/blocks/weight/weight_stats.dart';
import 'package:suivi/data/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<WeightGoalData> writeGoal(double start, double target) async {
    await database.setWeightGoal(
      startDate: DateTime(2026, 9, 1),
      startingWeight: start,
      targetWeight: target,
    );
    return (await database.weightGoalRow())!;
  }

  /// Objectif de perte : 85 kg → 80 kg.
  Future<WeightGoalData> lossGoal() => writeGoal(85, 80);

  /// Objectif de prise : 60 kg → 65 kg.
  Future<WeightGoalData> gainGoal() => writeGoal(60, 65);

  group('weightGoalProgress - perte de poids', () {
    test('départ : 0 %', () async {
      final r = weightGoalProgress(await lossGoal(), 85);
      expect(r.progress, 0);
      expect(r.rest, 5);
    });

    test('mi-course : 50 %', () async {
      final r = weightGoalProgress(await lossGoal(), 82.5);
      expect(r.progress, closeTo(0.5, 0.0001));
      expect(r.rest, closeTo(2.5, 0.0001));
    });

    test('objectif atteint : 100 % et reste nul', () async {
      final r = weightGoalProgress(await lossGoal(), 80);
      expect(r.progress, 1);
      expect(r.rest, 0);
    });

    test('dépassement : 100 % et reste négatif', () async {
      final r = weightGoalProgress(await lossGoal(), 78);
      expect(r.progress, 1, reason: 'la jauge reste pleine');
      expect(r.rest, -2);
    });

    test('prise de poids : reste positif avant objectif', () async {
      final r = weightGoalProgress(await gainGoal(), 62);
      expect(r.progress, closeTo(0.4, 0.0001));
      expect(r.rest, 3);
    });

    test('départ et objectif identiques : jauge pleine', () async {
      final goal = await writeGoal(80, 80);
      final r = weightGoalProgress(goal, 82);
      expect(r.progress, 1, reason: 'pas de division par zéro');
      expect(r.rest, 2);
    });
  });
}
