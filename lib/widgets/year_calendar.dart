import 'package:flutter/material.dart';

import '../core/models/period.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formats.dart';

/// Calendrier annuel réutilisable : une colonne par semaine, 7 lignes pour
/// les jours de la semaine (style « contribution graph »), l'année en haut
/// avec choix ◀ ▶.
///
/// Chaque jour de l'année [year] est un petit carré coloré via [dayColor]
/// (null = case neutre) et touchable via [onDayTap]. Le texte de l'année
/// s'affiche en haut, les mois au-dessus de leurs semaines.
class YearCalendar extends StatelessWidget {
  const YearCalendar({
    super.key,
    required this.year,
    this.dayColor,
    this.onDayTap,
    this.onYearChanged,
    this.today,
  });

  final int year;
  final Color? Function(DateTime day)? dayColor;
  final ValueChanged<DateTime>? onDayTap;

  /// Appelé avec l'année précédente/suivante ; si null, aucune navigation.
  final ValueChanged<int>? onYearChanged;
  final DateTime? today;

  static const double _labelWidth = 12;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(this.today ?? DateTime.now());
    final grid = _YearGrid(year);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _yearHeader(context),
        const SizedBox(height: 4),
        LayoutBuilder(
          builder: (context, constraints) {
            final cellSize =
                (constraints.maxWidth - _labelWidth) / grid.weeks;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _monthLabelRow(grid: grid, cellSize: cellSize),
                const SizedBox(height: 4),
                for (var weekday = 0; weekday < 7; weekday++)
                  _weekRow(
                    grid: grid,
                    weekday: weekday,
                    cellSize: cellSize,
                    today: today,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _yearHeader(BuildContext context) {
    return Row(
      children: [
        if (onYearChanged != null)
          _YearArrow(
            icon: Icons.chevron_left,
            onTap: () => onYearChanged!(year - 1),
          ),
        Expanded(
          child: Center(
            child: Text(
              '$year',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          ),
        ),
        if (onYearChanged != null)
          _YearArrow(
            icon: Icons.chevron_right,
            onTap: () => onYearChanged!(year + 1),
          ),
      ],
    );
  }

  /// Ligne des mois : chaque début de mois place son libellé au-dessus de
  /// la semaine où il commence (le texte peut déborder sur les semaines
  /// suivantes, à la façon de GitHub).
  Widget _monthLabelRow({required _YearGrid grid, required double cellSize}) {
    return Row(
      children: [
        const SizedBox(width: _labelWidth),
        for (var week = 0; week < grid.weeks; week++)
          SizedBox(
            width: cellSize,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                grid.monthLabelAt(week),
                softWrap: false,
                overflow: TextOverflow.visible,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Une ligne par jour de la semaine ; une colonne = une semaine.
  Widget _weekRow({
    required _YearGrid grid,
    required int weekday,
    required double cellSize,
    required DateTime today,
  }) {
    return Row(
      children: [
        SizedBox(
          width: _labelWidth,
          height: cellSize,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                weekdayNarrow[weekday],
                style: TextStyle(
                  fontSize: 9,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
        for (var week = 0; week < grid.weeks; week++)
          _dayCell(
            day: grid.dayAt(week, weekday),
            cellSize: cellSize,
            today: today,
          ),
      ],
    );
  }

  Widget _dayCell({
    required DateTime day,
    required double cellSize,
    required DateTime today,
  }) {
    final d = dateOnly(day);
    if (d.year != year) {
      return SizedBox(width: cellSize, height: cellSize);
    }

    final color = dayColor?.call(d);

    return SizedBox(
      width: cellSize,
      height: cellSize,
      child: InkWell(
        onTap: onDayTap == null ? null : () => onDayTap!(d),
        child: Container(
          margin: const EdgeInsets.all(0.25),
          decoration: BoxDecoration(
            color: color ?? AppColors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(1.5),
          ),
        ),
      ),
    );
  }
}

/// Grille de l'année : première colonne = semaine contenant le 1er janvier,
/// dernière colonne = semaine contenant le 31 décembre.
class _YearGrid {
  _YearGrid(int year) {
    final jan1 = DateTime(year, 1, 1);
    firstDay = jan1.subtract(Duration(days: jan1.weekday - 1));
    final dec31 = DateTime(year, 12, 31);
    lastDay = dec31.add(Duration(days: 7 - dec31.weekday));
    weeks = (lastDay.difference(firstDay).inDays ~/ 7) + 1;

    _monthStarts = [
      for (var m = 1; m <= 12; m++)
        DateTime(year, m, 1).difference(firstDay).inDays ~/ 7,
    ];
  }

  late final DateTime firstDay;
  late final DateTime lastDay;
  late final int weeks;
  late final List<int> _monthStarts;

  DateTime dayAt(int week, int weekday) =>
      firstDay.add(Duration(days: week * 7 + weekday));

  /// Libellé du mois commençant à la semaine [week], vide sinon.
  String monthLabelAt(int week) {
    final index = _monthStarts.indexOf(week);
    return index == -1 ? '' : monthShortNames[index];
  }
}

class _YearArrow extends StatelessWidget {
  const _YearArrow({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(icon, size: 20, color: AppColors.primary),
      ),
    );
  }
}