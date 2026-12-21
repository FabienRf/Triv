import '../../core/models/period.dart';
import '../../data/database/app_database.dart';

/// Tendance observée entre l'apport calorique moyen et la variation de poids.
enum CalorieWeightTrend {
  deficitLoss,
  surplusGain,
  deficitGain,
  surplusLoss,
  stable,
  insufficientData,
}

/// Résultat d'analyse inter-blocs (Nutrition ↔ Poids) sur une fenêtre donnée.
class CalorieWeightInsight {
  const CalorieWeightInsight({
    required this.windowDays,
    required this.loggedDietDays,
    required this.weighInsCount,
    required this.avgKcal,
    required this.avgCalorieDelta,
    required this.weightDeltaKg,
    required this.trend,
  });

  final int windowDays;
  final int loggedDietDays;
  final int weighInsCount;
  final double avgKcal;
  final double avgCalorieDelta;
  final double weightDeltaKg;
  final CalorieWeightTrend trend;

  bool get hasEnoughData => trend != CalorieWeightTrend.insufficientData;
}

/// Calcule la corrélation descriptive entre les calories saisies et
/// l'évolution du poids sur les [windowDays] derniers jours.
CalorieWeightInsight computeCalorieWeightCorrelation({
  required Map<DateTime, double> kcalByDay,
  required List<WeightEntry> weightEntries,
  required double dailyCalorieGoal,
  required DateTime today,
  int windowDays = 14,
}) {
  final end = dateOnly(today);
  final start = DateTime(end.year, end.month, end.day - (windowDays - 1));

  var kcalSum = 0.0;
  var dietDays = 0;
  for (final entry in kcalByDay.entries) {
    final d = dateOnly(entry.key);
    if (!d.isBefore(start) && !d.isAfter(end) && entry.value > 0) {
      kcalSum += entry.value;
      dietDays++;
    }
  }

  final weightsInWindow = weightEntries.where((w) {
    final d = dateOnly(w.day);
    return !d.isBefore(start) && !d.isAfter(end);
  }).toList()
    ..sort((a, b) => a.day.compareTo(b.day));

  if (dietDays < 2 || weightsInWindow.length < 2) {
    return CalorieWeightInsight(
      windowDays: windowDays,
      loggedDietDays: dietDays,
      weighInsCount: weightsInWindow.length,
      avgKcal: dietDays == 0 ? 0 : kcalSum / dietDays,
      avgCalorieDelta:
          dietDays == 0 ? 0 : (kcalSum / dietDays) - dailyCalorieGoal,
      weightDeltaKg: 0,
      trend: CalorieWeightTrend.insufficientData,
    );
  }

  final avgKcal = kcalSum / dietDays;
  final avgDelta = avgKcal - dailyCalorieGoal;
  final weightDelta =
      weightsInWindow.last.weightKg - weightsInWindow.first.weightKg;

  final CalorieWeightTrend trend;
  if (weightDelta.abs() < 0.15 && avgDelta.abs() < 100) {
    trend = CalorieWeightTrend.stable;
  } else if (avgDelta <= 0 && weightDelta <= 0) {
    trend = CalorieWeightTrend.deficitLoss;
  } else if (avgDelta > 0 && weightDelta > 0) {
    trend = CalorieWeightTrend.surplusGain;
  } else if (avgDelta <= 0 && weightDelta > 0) {
    trend = CalorieWeightTrend.deficitGain;
  } else {
    trend = CalorieWeightTrend.surplusLoss;
  }

  return CalorieWeightInsight(
    windowDays: windowDays,
    loggedDietDays: dietDays,
    weighInsCount: weightsInWindow.length,
    avgKcal: avgKcal,
    avgCalorieDelta: avgDelta,
    weightDeltaKg: weightDelta,
    trend: trend,
  );
}
