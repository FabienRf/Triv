import 'package:flutter/material.dart';

import '../../core/models/period.dart';
import '../../core/theme/app_colors.dart';
import '../../data/database/app_database.dart';

const List<String> _weekdaysFr = [
  'LUN',
  'MAR',
  'MER',
  'JEU',
  'VEN',
  'SAM',
  'DIM',
];
const List<String> _weekdaysEn = [
  'MON',
  'TUE',
  'WED',
  'THU',
  'FRI',
  'SAT',
  'SUN',
];

class _ScheduleRow {
  const _ScheduleRow(this.label, this.entry);

  final String label;
  final SleepEntry? entry;
}

/// Position d'un instant (minutes 0..1439) sur l'horloge « nuit » : le repère
/// est midi, si bien qu'un coucher du soir (ex. 21 h) et un réveil du matin
/// (ex. 7 h) suivent un ordre continu 540 < 1140 sans possible encoche.
/// Convertit aussi une position nuit en heure d'horloge (repère inverse).
int _night(int minutes) => (minutes - 720 + 1440) % 1440;
int _clock(int night) => (night + 720) % 1440;

/// Fenêtre de l'axe des heures d'un graphique de régularité, exprimée sur
/// l'horloge de nuit (repère midi).
///
/// La fenêtre est recadrée sur des **heures pleines** et le pas entre deux
/// graduations est un nombre entier d'heures. Chaque étiquette annonce donc
/// exactement l'heure qu'elle surmonte : sans ce cadrage, une graduation
/// tombant sur une demi-heure était arrondie à l'heure la plus proche et
/// décollait du point qu'elle annotait (jusqu'à 30 minutes d'écart visible
/// entre l'heure affichée et la position réelle du coucher ou du réveil).
class _ScheduleWindow {
  const _ScheduleWindow({
    required this.start,
    required this.span,
    required this.step,
  });

  /// Position de départ de la fenêtre (minutes, horloge de nuit).
  final int start;

  /// Durée totale de la fenêtre (minutes).
  final int span;

  /// Écart entre deux graduations (minutes, multiple de 60).
  final int step;
}

/// Graphique de régularité du sommeil sur les 7 derniers jours.
///
/// Une ligne par jour : un point à l'heure de coucher et un point à l'heure
/// de réveil, reliés par un trait fin (coucher à gauche, réveil à droite). La
/// fenêtre couvre « premier coucher − 1 h » à « dernier réveil + 1 h » sur
/// l'horloge de nuit, graduée par heures pleines. Aucune grille. Les jours
/// sans saisie restent affichés.
class SleepScheduleChart extends StatelessWidget {
  const SleepScheduleChart({
    super.key,
    required this.entries,
    required this.colorFor,
    this.locale = 'fr',
    this.today,
  });

  /// Entrées indexées par jour (dateOnly).
  final Map<DateTime, SleepEntry> entries;
  final Color Function(SleepEntry entry) colorFor;
  final String locale;
  final DateTime? today;

  static const double _rowHeight = 26;
  static const double _dayWidth = 34;
  static const double _dotRadius = 4.5;
  static const double _lineWidth = 2.5;
  static const double _axisTop = 16;
  static const int _tickCount = 5;

  /// Marge réservée à droite pour que la dernière étiquette d'heure reste
  /// entièrement lisible, sans être rognée par le bord du graphique.
  static const double _labelPad = 14;

  /// Fenêtre de nuit « entre le plus tôt au coucher moins 1 h et le plus tard
  /// au réveil plus 1 h », recadrée sur des heures pleines.
  static _ScheduleWindow _nightWindow({
    required int minBedN,
    required int maxWakeN,
  }) {
    // 1 h de marge de part et d'autre des données.
    final wantedStart = (minBedN - 60 + 1440) % 1440;
    final wantedEnd = (maxWakeN + 60) % 1440;
    // Départ recadré sur l'heure pleine la plus proche en dessous.
    final start = (wantedStart ~/ 60) * 60;
    var needed = wantedEnd - start;
    if (needed < 0) needed += 1440;
    // Pas entier d'heures, assez grand pour couvrir toute la fenêtre.
    var step = ((needed / (_tickCount - 1) / 60).ceil()) * 60;
    if (step < 60) step = 60;
    // La fenêtre ne peut pas dépasser un tour complet de l'horloge de nuit.
    final maxStep = 1440 ~/ (_tickCount - 1);
    if (step > maxStep) step = maxStep;
    return _ScheduleWindow(
      start: start,
      span: step * (_tickCount - 1),
      step: step,
    );
  }

  /// Étiquette d'une position de l'horloge de nuit : « 22h ».
  static String _hourLabel(int nightMinutes) {
    final clock = _clock(nightMinutes);
    return '${(clock ~/ 60) % 24}h';
  }

  /// 5 graduations réparties sur la fenêtre, au format « Xh ».
  static List<String> ticksFor({required int minBed, required int maxWake}) {
    final window = _nightWindow(
      minBedN: _night(minBed),
      maxWakeN: _night(maxWake),
    );
    return [
      for (var i = 0; i < _tickCount; i++)
        _hourLabel(window.start + i * window.step),
    ];
  }

  /// Position relative (0..1) d'un instant sur l'axe des heures.
  ///
  /// Sert à vérifier que les graduations et les points de données partagent
  /// la même échelle : l'heure annoncée par une graduation doit se trouver
  /// exactement à la position de la graduation correspondante.
  static double axisRatio({
    required int minutes,
    required int minBed,
    required int maxWake,
  }) {
    final window = _nightWindow(
      minBedN: _night(minBed),
      maxWakeN: _night(maxWake),
    );
    final pos = (_night(minutes) - window.start + 1440) % 1440;
    return (pos / window.span).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final reference = dateOnly(today ?? DateTime.now());
    final rows = <_ScheduleRow>[];
    for (var i = 0; i < 7; i++) {
      final day = dateOnly(reference.subtract(Duration(days: i)));
      final table = locale.startsWith('en') ? _weekdaysEn : _weekdaysFr;
      rows.add(_ScheduleRow(table[day.weekday - 1], entries[day]));
    }

    final filled = rows.where((r) => r.entry != null).toList();
    if (filled.isEmpty) {
      final window = _nightWindow(
        minBedN: _night(23 * 60),
        maxWakeN: _night(7 * 60),
      );
      return _chart(rows: rows, window: window);
    }

    var minBedN = _night(filled.first.entry!.bedtime);
    var maxWakeN = _night(filled.first.entry!.wakeTime);
    for (final r in filled.skip(1)) {
      final nb = _night(r.entry!.bedtime);
      final nw = _night(r.entry!.wakeTime);
      if (nb < minBedN) minBedN = nb;
      if (nw > maxWakeN) maxWakeN = nw;
    }
    final window = _nightWindow(minBedN: minBedN, maxWakeN: maxWakeN);
    return _chart(rows: rows, window: window);
  }

  Widget _chart({
    required List<_ScheduleRow> rows,
    required _ScheduleWindow window,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = _axisTop + rows.length * _rowHeight;
        return SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: _SchedulePainter(
              rows: rows,
              colorFor: colorFor,
              window: window,
            ),
          ),
        );
      },
    );
  }
}

class _SchedulePainter extends CustomPainter {
  const _SchedulePainter({
    required this.rows,
    required this.colorFor,
    required this.window,
  });

  final List<_ScheduleRow> rows;
  final Color Function(SleepEntry entry) colorFor;
  final _ScheduleWindow window;

  @override
  void paint(Canvas canvas, Size size) {
    const left = SleepScheduleChart._dayWidth;
    // La zone tracée s'arrête avant la marge réservée à la dernière
    // étiquette d'heure.
    final chartW = size.width - left - SleepScheduleChart._labelPad;
    final rowH = SleepScheduleChart._rowHeight;
    final axisTop = SleepScheduleChart._axisTop;
    final r = SleepScheduleChart._dotRadius + 1;

    double xOf(int minutes) {
      final nn = _night(minutes);
      final pos = (nn - window.start + 1440) % 1440;
      final ratio = (pos / window.span).clamp(0.0, 1.0);
      // Même référence de calcul que les graduations (ticks) : position
      // linéaire dans la fenêtre, sans offset, pour que les points de données
      // tombent exactement sous leurs étiquettes d'heure.
      return left + (chartW - 2 * r) * ratio;
    }

    // Graduations d'heures au-dessus des lignes. Chaque étiquette est
    // centrée sur sa graduation : elle tombe exactement sur l'heure
    // qu'elle annonce, donc sur le point de données correspondant.
    final ticks = [
      for (var i = 0; i < SleepScheduleChart._tickCount; i++)
        SleepScheduleChart._hourLabel(window.start + i * window.step),
    ];
    for (var i = 0; i < ticks.length; i++) {
      final cx = left + (chartW - 2 * r) * (i / (ticks.length - 1));
      _paintCentredText(canvas, size, ticks[i], cx, 10);
    }

    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      final y = axisTop + i * rowH + rowH / 2;

      _paintText(
        canvas,
        row.label,
        Offset(0, y - 7),
        fontSize: 11,
        align: TextAlign.center,
        color: AppColors.textSecondary,
        right: left,
      );

      final entry = row.entry;
      if (entry == null) continue;

      final line = Paint()
        ..color = colorFor(entry)
        ..strokeWidth = SleepScheduleChart._lineWidth
        ..strokeCap = StrokeCap.round;

      final bx = xOf(entry.bedtime);
      final wx = xOf(entry.wakeTime);
      canvas.drawLine(Offset(bx, y), Offset(wx, y), line);

      for (final x in [bx, wx]) {
        canvas.drawCircle(
          Offset(x, y),
          SleepScheduleChart._dotRadius + 1.5,
          Paint()..color = AppColors.surface,
        );
        canvas.drawCircle(
          Offset(x, y),
          SleepScheduleChart._dotRadius,
          Paint()..color = AppColors.primary,
        );
      }
    }
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset offset, {
    required double fontSize,
    TextAlign align = TextAlign.right,
    Color? color,
    double? right,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          color: color ?? AppColors.textSecondary,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: right == null ? 60 : (right - offset.dx));
    painter.paint(canvas, offset);
  }

  /// Écrit un texte centré sur [cx]. Le texte ne bouge que si le bord du
  /// graphique l'imposerait : l'étiquette reste donc exactement sous sa
  /// graduation.
  void _paintCentredText(
    Canvas canvas,
    Size size,
    String text,
    double cx,
    double fontSize,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, color: AppColors.textSecondary),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final w = painter.width;
    var x = cx - w / 2;
    if (x < 0) x = 0;
    if (x + w > size.width) x = size.width - w;
    painter.paint(canvas, Offset(x, 0));
  }

  @override
  bool shouldRepaint(covariant _SchedulePainter oldDelegate) =>
      oldDelegate.rows != rows ||
      oldDelegate.window.start != window.start ||
      oldDelegate.window.span != window.span ||
      oldDelegate.window.step != window.step;
}
