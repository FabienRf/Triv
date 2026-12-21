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

/// Bloc Hydratation : suivi quotidien de la consommation d'eau (en ml),
/// graphique par période, raccourcis d'ajout rapide et objectif journalier.
class HydrationBlockPage extends StatefulWidget {
  const HydrationBlockPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<HydrationBlockPage> createState() => _HydrationBlockPageState();
}

class _HydrationBlockPageState extends State<HydrationBlockPage> {
  Period _period = Period.month;
  DateTime? _customStart;
  Map<DateTime, int> _totalsByDay = const {};
  List<HydrationEntry> _todayEntries = const [];
  int _goalMl = 2000;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final today = dateOnly(DateTime.now());
    final range =
        resolveRange(period: _period, today: today, customStart: _customStart);
    final totals =
        await widget.database.hydrationTotalsBetween(range.start, range.end);
    final todayEntries = await widget.database.hydrationEntriesForDay(today);
    final goalMl = await widget.database.getHydrationGoalMl();

    if (!mounted) return;
    setState(() {
      _totalsByDay = totals;
      _todayEntries = todayEntries;
      _goalMl = goalMl;
      _loaded = true;
    });
  }

  Future<void> _quickAdd(int ml) async {
    final today = dateOnly(DateTime.now());
    await widget.database.addHydrationEntry(day: today, amountMl: ml);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.waterAdded(ml))),
    );
  }

  Future<void> _editGoal() async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: '$_goalMl');
    final result = await showDialog<int>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.waterGoal),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.waterGoalMl),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final val = int.tryParse(controller.text.trim());
              Navigator.of(dialogCtx).pop(val);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || result <= 0 || !mounted) return;
    await widget.database.setHydrationGoalMl(result);
    await _load();
  }

  int get _todayTotal {
    var sum = 0;
    for (final e in _todayEntries) {
      sum += e.amountMl;
    }
    return sum;
  }

  int _avg7d() {
    final today = dateOnly(DateTime.now());
    var sum = 0;
    var count = 0;
    for (var i = 0; i < 7; i++) {
      final d = today.subtract(Duration(days: i));
      final v = _totalsByDay[d];
      if (v != null && v > 0) {
        sum += v;
        count++;
      }
    }
    return count == 0 ? 0 : (sum / count).round();
  }

  List<BlockStat> _stats(AppLocalizations l10n) {
    final avg = _avg7d();
    final todayTotal = _todayTotal;
    final pct = _goalMl <= 0 ? 0 : ((todayTotal / _goalMl) * 100).round();
    return [
      BlockStat(
        label: l10n.waterTodayTotal,
        value: '$todayTotal / $_goalMl ml ($pct%)',
        icon: Icons.water_drop_outlined,
      ),
      BlockStat(
        label: l10n.waterAvg7d,
        value: avg == 0 ? l10n.noData : '$avg ml',
        icon: Icons.bar_chart_outlined,
      ),
    ];
  }

  Widget _topWidget(AppLocalizations l10n) {
    final todayTotal = _todayTotal;
    final progress =
        _goalMl <= 0 ? 0.0 : (todayTotal / _goalMl).clamp(0.0, 1.0);
    final remaining = _goalMl - todayTotal;
    return Container(
      padding: const EdgeInsets.all(16),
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
                  '$todayTotal / $_goalMl ml',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ),
              IconButton(
                onPressed: _editGoal,
                icon: const Icon(Icons.edit_outlined, size: 18),
                color: AppColors.textSecondary,
                tooltip: l10n.waterGoal,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            remaining <= 0
                ? l10n.waterGoalReached
                : l10n.waterRemaining(remaining),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final amount in const [200, 250, 500])
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16),
                  label: Text('+$amount ml'),
                  onPressed: () => _quickAdd(amount),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chart(AppLocalizations l10n) {
    final today = dateOnly(DateTime.now());
    final days = [
      for (var i = 13; i >= 0; i--) today.subtract(Duration(days: i)),
    ];
    final maxVal = [
      _goalMl.toDouble(),
      for (final d in days) (_totalsByDay[d] ?? 0).toDouble(),
    ].reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 190,
      child: BarChart(
        BarChartData(
          maxY: (maxVal * 1.15).clamp(500, 10000),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: (_goalMl / 2).clamp(250, 2000).toDouble(),
            getDrawingHorizontalLine: (_) => FlLine(
              color: AppColors.outlineVariant,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                getTitlesWidget: (val, _) => Text(
                  '${val.round()}',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, _) {
                  final idx = val.toInt();
                  if (idx < 0 || idx >= days.length || idx % 3 != 0) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      formatDayMonth(days[idx]),
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < days.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: (_totalsByDay[days[i]] ?? 0).toDouble(),
                    width: 12,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                    color: (_totalsByDay[days[i]] ?? 0) >= _goalMl
                        ? AppColors.primary
                        : AppColors.primary.withValues(alpha: 0.35),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _entriesFooter(AppLocalizations l10n) {
    if (_todayEntries.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.waterTodayEntries,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          for (final entry in _todayEntries)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.water_drop_outlined, color: AppColors.textSecondary, size: 18),
              title: Text(
                '${entry.amountMl} ml',
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete_outline, size: 18, color: AppColors.textSecondary),
                onPressed: () async {
                  await widget.database.deleteHydrationEntry(entry.id);
                  await _load();
                },
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.hydration)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return BlockPage(
      title: l10n.hydration,
      filters: PeriodFilterBar(
        initial: _period,
        customStart: _customStart,
        showCustomStart: true,
        onChanged: (p) {
          setState(() {
            _period = p;
            _customStart = null;
          });
          _load();
        },
        onCustomStart: (d) {
          setState(() => _customStart = d);
          _load();
        },
        onClearCustomStart: () {
          setState(() => _customStart = null);
          _load();
        },
      ),
      topWidget: _topWidget(l10n),
      chart: _chart(l10n),
      stats: _stats(l10n),
      footerWidget: _entriesFooter(l10n),
      form: HydrationForm(
        database: widget.database,
        day: dateOnly(DateTime.now()),
        onSaved: _load,
      ),
    );
  }
}

/// Formulaire de saisie manuelle d'une prise d'eau.
class HydrationForm extends StatefulWidget {
  const HydrationForm({
    super.key,
    required this.database,
    required this.day,
    required this.onSaved,
  });

  final AppDatabase database;
  final DateTime day;
  final VoidCallback onSaved;

  @override
  State<HydrationForm> createState() => _HydrationFormState();
}

class _HydrationFormState extends State<HydrationForm> {
  final TextEditingController _controller = TextEditingController(text: '250');
  late DateTime _day = dateOnly(widget.day);
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save([int? preset]) async {
    final amount = preset ?? int.tryParse(_controller.text.trim());
    if (amount == null || amount <= 0 || _saving) return;
    setState(() => _saving = true);
    await widget.database.addHydrationEntry(day: _day, amountMl: amount);
    widget.onSaved();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.waterAdded(amount))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _day,
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
            );
            if (picked != null && mounted) {
              setState(() => _day = dateOnly(picked));
            }
          },
          icon: const Icon(Icons.calendar_month_outlined, size: 18),
          label: Text(formatDate(_day)),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final ml in const [150, 250, 330, 500, 750])
              ChoiceChip(
                label: Text('$ml ml'),
                selected: _controller.text.trim() == '$ml',
                onSelected: (_) => setState(() => _controller.text = '$ml'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.waterCustomAmount),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saving ? null : () => _save(),
          child: Text(_saving ? l10n.saving : l10n.save),
        ),
      ],
    );
  }
}
