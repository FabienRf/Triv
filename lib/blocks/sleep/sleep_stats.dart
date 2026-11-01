import '../../core/models/period.dart';
import '../../data/database/app_database.dart';

/// Dernière nuit complète affichée.
///
/// Une entrée est rattachée au soir où la nuit commence : la nuit du 27/09 au
/// 28/09 est enregistrée à la date du 27/09. Le 28/09 au matin, la dernière
/// nuit terminée est donc celle du 27/09. La nuit en cours reste saisissable
/// (pour noter l'heure de coucher en avance) mais n'est pas affichée.
DateTime lastCompleteNight(DateTime today) =>
    dateOnly(today).subtract(const Duration(days: 1));

/// Durée d'une nuit en minutes, en gérant les couchers après minuit.
int sleepDurationMinutes(SleepEntry e) {
  final d = e.wakeTime - e.sleepTime;
  return d < 0 ? d + 1440 : d;
}

/// Temps mis à s'endormir, en minutes, en gérant les couchers après minuit.
int fallAsleepMinutes(SleepEntry e) {
  final d = e.sleepTime - e.bedtime;
  return d < 0 ? d + 1440 : d;
}

/// Heure d'horloge moyenne, juste même si des couchers passent après minuit.
///
/// Une moyenne arithmétique de minutes depuis minuit est fausse dès qu'un coucher
/// est après minuit : 23:00 et 00:30 donneraient 11:45. Les heures sont donc
/// ramenées sur un axe continu qui traverse minuit — même convention que le
/// graphique du bloc Sommeil — avant d'être moyennées, puis remises sur
/// l'horloge. Les heures de coucher se répartissent autour de minuit, ce qui
/// rend ce décalage valide.
int averageClockMinutes(Iterable<int> minutes) {
  if (minutes.isEmpty) return 0;
  var sum = 0;
  var count = 0;
  for (final m in minutes) {
    sum += (m - 720 + 1440) % 1440;
    count++;
  }
  return ((sum / count + 720) % 1440).round();
}

/// Moyennes des nuits des 7 derniers jours (fenêtre glissante terminating
/// aujourd'hui). Partagé par le bloc Sommeil et la page Menu pour n'avoir
/// qu'un seul calcul.
class SleepAverages7d {
  const SleepAverages7d({
    required this.nights,
    required this.durationHours,
    required this.bedtime,
    required this.fallAsleep,
    required this.feeling,
  });

  /// Nombre de nuits renseignées sur la fenêtre (0 = aucune donnée).
  final int nights;

  /// Durée moyenne en heures (une décimale utile pour l'affichage compact).
  final double durationHours;

  /// Heure de coucher moyenne, en minutes depuis minuit.
  final int bedtime;

  /// Temps moyen mis à s'endormir, en minutes.
  final int fallAsleep;

  /// Ressenti moyen sur 5.
  final double feeling;

  /// Durée moyenne formatée pour l'affichage, en minutes.
  int get durationMinutes => (durationHours * 60).round();

  bool get hasData => nights > 0;
}

/// Moyenne des nuits comprises entre [through] - 6 jours et [through] (inclus).
///
/// Renvoie `null` si aucune nuit n'est renseignée sur la fenêtre, pour que
/// l'appelant puisse masquer la ligne plutôt qu'afficher une moyenne vide.
/// [through] est le jour de la dernière nuit complète (voir
/// [lastCompleteNight]) : la nuit en cours, incomplète, n'entre pas dans la
/// moyenne.
SleepAverages7d? sleepAverages7d(
  Iterable<SleepEntry> entries, {
  required DateTime through,
}) {
  final end = dateOnly(through);
  final start = end.subtract(const Duration(days: 6));
  final recent = entries
      .where((e) {
        final d = dateOnly(e.day);
        return !d.isBefore(start) && !d.isAfter(end);
      })
      .toList();

  if (recent.isEmpty) return null;

  double average(Iterable<num> values) {
    var sum = 0.0;
    var count = 0;
    for (final v in values) {
      sum += v;
      count++;
    }
    return count == 0 ? 0 : sum / count;
  }

  final durations = recent.map(sleepDurationMinutes).toList();
  final bedtimes = recent.map((e) => e.bedtime).toList();
  final asleep = recent.map(fallAsleepMinutes).toList();
  final feelings = recent.map((e) => e.feeling.clamp(1, 5)).toList();

  return SleepAverages7d(
    nights: recent.length,
    durationHours: average(durations) / 60,
    bedtime: averageClockMinutes(bedtimes),
    fallAsleep: average(asleep).round(),
    feeling: average(feelings),
  );
}
