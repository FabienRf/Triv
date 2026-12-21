import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:suivi/blocks/correlation/calorie_weight_correlation.dart';
import 'package:suivi/core/models/block_config.dart';
import 'package:suivi/core/models/period.dart';
import 'package:suivi/data/backup/auto_backup_service.dart';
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

  group('Blocs personnalisables (BlockConfigCodec)', () {
    test('décode les valeurs par défaut si vide et garantit >= 1 bloc visible',
        () {
      final defaults = BlockConfigCodec.decode('');
      expect(defaults.map((e) => e.id), AppBlockId.values);
      expect(defaults.every((e) => e.visible), isTrue);

      const allHidden = '[{"id":"sleep","visible":false},'
          '{"id":"weight","visible":false},'
          '{"id":"diet","visible":false},'
          '{"id":"hydration","visible":false}]';
      final decoded = BlockConfigCodec.decode(allHidden);
      expect(decoded.any((e) => e.visible), isTrue);
    });

    test('conserve l\'ordre personnalisé et ajoute les nouveaux blocs', () {
      const custom =
          '[{"id":"diet","visible":true},{"id":"sleep","visible":false}]';
      final decoded = BlockConfigCodec.decode(custom);
      expect(decoded[0].id, AppBlockId.diet);
      expect(decoded[0].visible, isTrue);
      expect(decoded[1].id, AppBlockId.sleep);
      expect(decoded[1].visible, isFalse);
      expect(
        decoded.map((e) => e.id),
        containsAll([AppBlockId.weight, AppBlockId.hydration]),
      );
    });
  });

  group('Bloc Hydratation', () {
    test('ajout, total du jour, plage, suppression et backup', () async {
      final today = dateOnly(DateTime.now());
      final id1 = await database.addHydrationEntry(day: today, amountMl: 250);
      await database.addHydrationEntry(day: today, amountMl: 500);
      expect(await database.hydrationTotalForDay(today), 750);

      await database.deleteHydrationEntry(id1);
      expect(await database.hydrationTotalForDay(today), 500);

      final exported = await BackupService(database).exportJson();
      await database.setHydrationGoalMl(2500);
      await BackupService(database).importBackup(exported);
      expect(await database.hydrationTotalForDay(today), 500);
    });
  });

  group('Corrélation inter-bloc Calories ↔ Poids', () {
    test('détecte déficit + perte de poids', () async {
      final today = dateOnly(DateTime(2026, 12, 14));
      await database.upsertWeightEntry(
        day: today.subtract(const Duration(days: 10)),
        weightKg: 75.0,
      );
      await database.upsertWeightEntry(day: today, weightKg: 74.2);
      final weights = await database.allWeightEntries();

      final insight = computeCalorieWeightCorrelation(
        kcalByDay: {
          today.subtract(const Duration(days: 2)): 1700,
          today.subtract(const Duration(days: 1)): 1800,
        },
        weightEntries: weights,
        dailyCalorieGoal: 2000,
        today: today,
      );

      expect(insight.hasEnoughData, isTrue);
      expect(insight.trend, CalorieWeightTrend.deficitLoss);
      expect(insight.weightDeltaKg, closeTo(-0.8, 0.001));
    });

    test('retourne insufficientData si moins de 2 jours de repas ou pesées', () {
      final today = dateOnly(DateTime(2026, 12, 14));
      final insight = computeCalorieWeightCorrelation(
        kcalByDay: {today: 1800},
        weightEntries: const [],
        dailyCalorieGoal: 2000,
        today: today,
      );
      expect(insight.trend, CalorieWeightTrend.insufficientData);
    });
  });

  group('Sauvegarde automatique planifiée (rotation max 2 versions)', () {
    test('conserve au maximum 2 fichiers et supprime les plus anciens',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('triv_autobackup_');
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      var now = DateTime(2026, 12, 10, 8, 0, 0);
      final service = AutoBackupService(
        database: database,
        directory: tempDir,
        clock: () => now,
      );

      await database.setAutoBackupEnabled(true);

      // 1re sauvegarde
      final f1 = await service.runIfDue();
      expect(f1, isNotNull);
      expect(await service.listBackups(), hasLength(1));

      // Moins de 24h plus tard : pas de nouvelle sauvegarde
      now = now.add(const Duration(hours: 12));
      expect(await service.runIfDue(), isNull);

      // 2e sauvegarde (+24h)
      now = now.add(const Duration(hours: 13));
      final f2 = await service.runIfDue();
      expect(f2, isNotNull);
      expect(await service.listBackups(), hasLength(2));

      // 3e sauvegarde (+24h) : l'ancienne (f1) doit être supprimée -> max 2 !
      now = now.add(const Duration(hours: 25));
      final f3 = await service.runIfDue();
      expect(f3, isNotNull);
      final remaining = await service.listBackups();
      expect(remaining, hasLength(2));
      expect(await f1!.exists(), isFalse);
      expect(await f2!.exists(), isTrue);
      expect(await f3!.exists(), isTrue);
    });
  });
}
