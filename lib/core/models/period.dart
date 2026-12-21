/// Période de filtrage et plage de dates pour l'ensemble des blocs.
library;

import '../../l10n/app_localizations.dart';

final DateTime globalEarliest = DateTime(2000);

enum Period {
  month,
  sixMonths,
  year,
  all,
}

/// Longueur en jours des périodes de filtre.
///
/// Les périodes sont des fenêtres **glissantes** calées sur un nombre de
/// jours, et non sur des mois calendaires : « 1 mois » couvre toujours les
/// 30 derniers jours, que l'on soit le 3 ou le 28 du mois. Les bornes
/// sont donc exprimées en jours pour que le filtre et le graphique
/// raconte exactement la même période.
const int periodMonthDays = 30;
const int periodSixMonthsDays = 180;
const int periodYearDays = 365;

/// Libellé d'une période (filtre de graphiques).
///
/// Les périodes sont des fenêtres glissantes exprimées en jours
/// (`periodMonthDays`, `periodSixMonthsDays`, `periodYearDays`) : on affiche
/// donc le nombre de jours (« 30 jours », « 180 jours », etc.) plutôt que
/// « X mois », pour que le libellé corresponde exactement à la plage filtrée.
String periodName(Period period, AppLocalizations l10n) => switch (period) {
      Period.month => l10n.periodDays(periodMonthDays),
      Period.sixMonths => l10n.periodDays(periodSixMonthsDays),
      Period.year => l10n.periodDays(periodYearDays),
      Period.all => l10n.periodAll,
    };

class PeriodRange {
  const PeriodRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  bool contains(DateTime day) => !day.isBefore(start) && !day.isAfter(end);
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

PeriodRange resolveRange({
  required Period period,
  required DateTime today,
  DateTime? customStart,
}) {
  final end = dateOnly(today);
  if (customStart != null) {
    final s = dateOnly(customStart);
    return PeriodRange(start: s.isAfter(end) ? end : s, end: end);
  }
  final days = switch (period) {
    Period.month => periodMonthDays,
    Period.sixMonths => periodSixMonthsDays,
    Period.year => periodYearDays,
    Period.all => null,
  };
  if (days == null) {
    return PeriodRange(start: globalEarliest, end: end);
  }
  // Fenêtre glissante de [days] jours, aujourd'hui compris. La borne est
  // construite via le constructeur `DateTime` (et non une durée) pour rester
  // à minuit local même au passage de l'heure d'été.
  final start = DateTime(end.year, end.month, end.day - (days - 1));
  return PeriodRange(start: start, end: end);
}