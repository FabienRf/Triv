import 'package:flutter_test/flutter_test.dart';

import 'package:suivi/core/models/period.dart';

/// Nombre de jours calendaires entre deux dates (insensible à l'heure d'été).
int _daysBetween(DateTime a, DateTime b) => DateTime.utc(
      b.year,
      b.month,
      b.day,
    ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

void main() {
  group('resolveRange', () {
    test('1 mois = les 30 derniers jours', () {
      final r = resolveRange(period: Period.month, today: DateTime(2026, 10, 21));
      expect(r.end, DateTime(2026, 10, 21));
      expect(r.start, DateTime(2026, 9, 22));
      expect(_daysBetween(r.start, r.end) + 1, 30);
    });

    test('6 mois = les 180 derniers jours', () {
      final r =
          resolveRange(period: Period.sixMonths, today: DateTime(2026, 10, 21));
      expect(r.start, DateTime(2026, 4, 25));
      expect(_daysBetween(r.start, r.end) + 1, 180);
    });

    test('1 an = les 365 derniers jours', () {
      final r = resolveRange(period: Period.year, today: DateTime(2026, 10, 21));
      expect(r.start, DateTime(2025, 10, 22));
      expect(_daysBetween(r.start, r.end) + 1, 365);
    });

    test('la fenêtre est glissante, pas calée sur le mois courant', () {
      // Le 3 du mois, « 1 mois » couvre bien 30 jours et non les 3 jours
      // écoulés depuis le début du mois.
      final r = resolveRange(period: Period.month, today: DateTime(2026, 10, 3));
      expect(r.start, DateTime(2026, 9, 4));
      expect(_daysBetween(r.start, r.end) + 1, 30);
    });

    test('tout = depuis 2000', () {
      final r = resolveRange(period: Period.all, today: DateTime(2026, 10, 21));
      expect(r.start, globalEarliest);
      expect(r.end, DateTime(2026, 10, 21));
    });

    test('départ personnalisé : la plage est bornée par aujourd\'hui', () {
      final r = resolveRange(
        period: Period.month,
        today: DateTime(2026, 10, 21),
        customStart: DateTime(2026, 9, 1),
      );
      expect(r.start, DateTime(2026, 9, 1));
      expect(r.end, DateTime(2026, 10, 21));

      final future = resolveRange(
        period: Period.month,
        today: DateTime(2026, 10, 21),
        customStart: DateTime(2026, 12, 1),
      );
      expect(future.start, DateTime(2026, 10, 21));
    });

    test('les bornes restent à minuit local (passage de l\'heure d\'été)', () {
      // Semaine du changement d'heure : les bornes doivent rester à 00h00.
      final r = resolveRange(period: Period.year, today: DateTime(2026, 10, 21));
      expect(r.start.hour, 0);
      expect(r.start.minute, 0);
      expect(r.end.hour, 0);
      expect(r.end.minute, 0);
    });
  });
}
