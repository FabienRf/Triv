import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/models/period.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../data/database/app_database.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../block_page.dart';
import '../period_filter.dart';
import 'goal_form.dart';
import 'weight_entries_sheet.dart';
import 'weight_form.dart';
import 'weight_stats.dart';

/// Bloc Poids réel : évolution en graphique linéaire, statistiques de
/// période et barre de progression vers l'objectif (prise ou perte).
class WeightBlockPage extends StatefulWidget {
  const WeightBlockPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<WeightBlockPage> createState() => _WeightBlockPageState();
}

class _WeightBlockPageState extends State<WeightBlockPage> {
  Period _period = Period.month;
  DateTime? _customStart;
  List<WeightEntry> _entries = const [];
  WeightEntry? _latest;
  WeightGoalData? _goal;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final today = dateOnly(DateTime.now());
    final base =
        resolveRange(period: _period, today: today, customStart: _customStart);
    final entries = await widget.database.weightEntriesBetween(base.start, base.end);
    final goal = await widget.database.weightGoalRow();
    // Dernière pesée connue, toutes périodes confondues : c'est elle qui
    // fait référence pour le poids actuel et l'écart à l'objectif, même si
    // elle est antérieure à la période affichée.
    final latest = await widget.database.latestWeightEntry();

    if (!mounted) return;
    setState(() {
      _entries = entries;
      _latest = latest;
      _goal = goal;
      _loaded = true;
    });
  }

  void _selectPeriod(Period period) {
    setState(() {
      _period = period;
      _customStart = null;
    });
    _load();
  }

  void _setCustomStart(DateTime? start) {
    setState(() => _customStart = start);
    _load();
  }

  void _handleSaved() => _load();

  /// Dernière pesée connue (toutes périodes confondues).
  WeightEntry? get _currentWeight => _latest;

  List<BlockStat> _stats(AppLocalizations l10n) {
    if (_entries.isEmpty) {
      return [
        BlockStat(
          label: l10n.periodLabel,
          value: l10n.noData,
          icon: Icons.bar_chart_outlined,
        ),
      ];
    }
    final first = _entries.first.weightKg;
    final last = _entries.last.weightKg;
    final diff = last - first;
    final diffText = '${diff >= 0 ? '+' : ''}${formatNumber(diff)} kg';

    return [
      BlockStat(
        label: l10n.evolutionPeriod,
        value: diffText,
        icon: Icons.trending_up,
      ),
      BlockStat(
        label: l10n.startWeight,
        value: '${formatNumber(first)} kg',
        icon: Icons.monitor_weight_outlined,
      ),
      BlockStat(
        label: l10n.gapToGoal,
        value: _goal == null ? '—' : _goalRemaining(l10n),
        icon: Icons.flag_outlined,
      ),
    ];
  }

  String _goalRemaining(AppLocalizations l10n) {
    final current = _currentWeight?.weightKg;
    // Sans aucune pesée, l'écart à l'objectif est inconnu : on ne le
    // calcule pas contre 0 kg (ce qui affichait « Dépassé de 80 kg »).
    if (current == null) return '—';
    final rest = weightGoalProgress(_goal!, current).rest;
    if (rest == 0) return l10n.goalReached;
    return rest > 0
        ? l10n.goalRemaining(formatNumber(rest))
        : l10n.goalOvershot(formatNumber(-rest));
  }

  double _progress() =>
      weightGoalProgress(_goal!, _currentWeight?.weightKg ?? _goal!.startingWeight)
          .progress;

  Widget _topWidget() {
    final current = _currentWeight;
    final goal = _goal;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.currentWeight,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              IconButton(
                onPressed: () =>
                    goal == null ? _promptAddGoal() : _promptEditGoal(goal),
                icon: Icon(
                  goal == null ? Icons.flag_outlined : Icons.edit_outlined,
                  size: 20,
                ),
                color: AppColors.textSecondary,
                tooltip: goal == null ? l10n.addGoal : l10n.editGoal,
              ),
              IconButton(
                onPressed: () => showWeightEntriesSheet(
                  context,
                  database: widget.database,
                  onChanged: _handleSaved,
                ),
                icon: const Icon(Icons.more_horiz),
                color: AppColors.textSecondary,
                tooltip: l10n.manageWeighIns,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: current == null
                ? Text(
                    '—',
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : Text.rich(
                    TextSpan(
                      text: formatNumber(current.weightKg),
                      style: textTheme.headlineMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      children: [
                        TextSpan(
                          text: '  kg',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          if (goal != null) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: _progress(),
                  minHeight: 8,
                  backgroundColor: AppColors.surfaceContainerHighest,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.adjust,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.goalSummary(
                        (_progress() * 100).round(),
                        _goalRemaining(l10n),
                        formatNumber(goal.targetWeight),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_goal == null) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonalIcon(
                  onPressed: _promptAddGoal,
                  icon: const Icon(Icons.flag_outlined, size: 18),
                  label: Text(l10n.addGoal),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _promptAddGoal() {
    showBlockFormSheet(
      context,
      title: context.l10n.addWeightGoalTitle,
      form: GoalForm(
        database: widget.database,
        currentWeight: _currentWeight?.weightKg,
        onSaved: _handleSaved,
      ),
    );
  }

  void _promptEditGoal(WeightGoalData goal) {
    showBlockFormSheet(
      context,
      title: context.l10n.editWeightGoalTitle,
      form: GoalForm(
        database: widget.database,
        goal: goal,
        currentWeight: _currentWeight?.weightKg,
        onSaved: _handleSaved,
      ),
    );
  }

  Widget _statsRow() {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final stats = _stats(l10n);
    return Row(
      children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stats[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stats[i].value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _chart() {
    if (_entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            context.l10n.usePlusForWeighIn,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    // Toutes les pesées de la période sont tracées : l'axe des abscisses est
    // calé sur les dates réelles, donc un trou de plusieurs semaines se voit
    // au lieu d'être écrasé, et les pesées anciennes ne disparaissent plus
    // du graphique.
    return SizedBox(
      height: 180,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        child: _WeightLineChart(entries: _entries),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.weightTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return BlockPage(
      title: l10n.weightTitle,
      filters: PeriodFilterBar(
        initial: _period,
        onChanged: _selectPeriod,
        showCustomStart: true,
        customStart: _customStart,
        onCustomStart: _setCustomStart,
        onClearCustomStart: () {
          if (_customStart != null) _setCustomStart(null);
        },
      ),
      topWidget: _topWidget(),
      chart: _chart(),
      stats: _stats(l10n),
      statsLayout: _statsRow(),
      form: WeightForm(
        database: widget.database,
        day: dateOnly(DateTime.now()),
        onSaved: _handleSaved,
      ),
    );
  }
}

class _WeightLineChart extends StatelessWidget {
  const _WeightLineChart({required this.entries});

  final List<WeightEntry> entries;

  @override
  Widget build(BuildContext context) {
    final weights = entries.map((e) => e.weightKg).toList();
    final minW = weights.reduce((a, b) => a < b ? a : b);
    final maxW = weights.reduce((a, b) => a > b ? a : b);
    final n = entries.length;
    final showDates = n <= 30;

    // Abscisses calées sur les dates réelles : l'écart entre deux pesées est
    // proportionnel au nombre de jours qui les séparent, ce qui rend
    // lisibles les longues périodes sans pesée.
    final origin = entries.first.day;
    final days = <int>[
      for (final e in entries)
        DateTime.utc(e.day.year, e.day.month, e.day.day)
            .difference(DateTime.utc(origin.year, origin.month, origin.day))
            .inDays,
    ];
    final lastDay = days.last;
    final maxX = lastDay > 0 ? lastDay.toDouble() : 1.0;

    // Les dates de l'axe du bas : au plus quatre étiquettes, posées sur des
    // journées entières pour qu'elles tombent exactement sous les points.
    final dayInterval = lastDay <= 3 ? 1.0 : (lastDay / 3).ceilToDouble();

    // L'axe des poids reste lisible : les bornes sont alignées sur un pas
    // « rond », ce qui donne au plus 5 graduations, toutes à espacement égal.
    final axis = _weightAxis(minW, maxW);
    final minY = axis.minY;
    final maxY = axis.maxY;
    final step = axis.step;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        clipData: const FlClipData.all(),
        lineTouchData: const LineTouchData(enabled: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: step,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.outlineVariant,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: step,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: dayInterval,
              getTitlesWidget: (value, meta) {
                final day = value.round();
                if (day < 0 || day > lastDay) return const SizedBox.shrink();
                // Construit via le constructeur `DateTime` pour rester à
                // minuit local au passage de l'heure d'été.
                final date = DateTime(
                  origin.year,
                  origin.month,
                  origin.day + day,
                );
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    formatDayMonth(date),
                    style: TextStyle(
                      fontSize: 9,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < n; i++)
                FlSpot(days[i].toDouble(), entries[i].weightKg),
            ],
            color: AppColors.primary,
            barWidth: 3,
            isCurved: false,
            dotData: FlDotData(
              show: showDates,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: 3,
                color: AppColors.primary,
                strokeWidth: 1.5,
                strokeColor: AppColors.surface,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bornes et pas de l'axe des poids.
///
/// Les bornes sont calées sur un multiple du pas : les graduations affichées
/// sont donc exactement les multiples du pas, à espacement régulier, et au
/// plus 5 valeurs. Le pas est le plus petit « rond » qui respecte cette
/// limite ; deux intervalles sont toujours conservés pour que la courbe ne
/// colle pas aux bords.
({double minY, double maxY, double step}) _weightAxis(
  double minW,
  double maxW,
) {
  const steps = [1.0, 2.0, 5.0, 10.0, 20.0, 25.0, 50.0, 100.0];
  for (final step in steps) {
    final minY = (minW / step).floorToDouble() * step;
    var maxY = (maxW / step).ceilToDouble() * step;
    while (maxY - minY < 2 * step) {
      maxY += step;
    }
    if ((maxY - minY) / step + 1 <= 5) {
      return (minY: minY, maxY: maxY, step: step);
    }
  }
  final step = ((maxW - minW) / 4).ceilToDouble().clamp(1.0, 1000.0);
  return (
    minY: (minW / step).floorToDouble() * step,
    maxY: (maxW / step).ceilToDouble() * step,
    step: step,
  );
}