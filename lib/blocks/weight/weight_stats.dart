import '../../data/database/app_database.dart';

/// Progression vers l'objectif de poids et écart restant, calculés à partir
/// d'un poids courant. Partagé par le bloc Poids et la page Menu.
///
/// `rest` est positif tant qu'il reste à perdre (ou à prendre) et négatif
/// une fois l'objectif dépassé. La progression vaut 1 quand le poids de
/// départ et l'objectif sont identiques.
({double progress, double rest}) weightGoalProgress(
  WeightGoalData goal,
  double currentKg,
) {
  final gain = goal.startingWeight < goal.targetWeight;
  final total = gain
      ? goal.targetWeight - goal.startingWeight
      : goal.startingWeight - goal.targetWeight;
  final done = gain ? currentKg - goal.startingWeight : goal.startingWeight - currentKg;
  final progress = total == 0 ? 1.0 : (done / total).clamp(0.0, 1.0).toDouble();

  var rest = currentKg - goal.targetWeight;
  if (gain) rest = rest.abs();

  return (progress: progress, rest: rest);
}
