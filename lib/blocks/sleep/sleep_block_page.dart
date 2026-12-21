import 'package:flutter/material.dart';

import '../../core/models/period.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../data/database/app_database.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../../widgets/sleep_schedule_chart.dart';
import '../../widgets/year_calendar.dart';
import '../block_page.dart';
import 'sleep_stats.dart';

/// Bloc Sommeil réel : calendrier annuel par durée de sommeil,
/// statistiques de l'année et saisie manuelle (une entrée par jour).
///
/// Convention : une entrée est rattachée au soir où la nuit commence, le
/// réveil tombe donc le lendemain matin. La nuit affichée est la dernière
/// complète (voir [lastCompleteNight]) ; la nuit en cours reste saisissable
/// pour noter l'heure de coucher en avance.
class SleepBlockPage extends StatefulWidget {
  const SleepBlockPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<SleepBlockPage> createState() => _SleepBlockPageState();
}

class _SleepBlockPageState extends State<SleepBlockPage> {
  late int _year = DateTime.now().year;
  Map<DateTime, SleepEntry> _byDay = const {};
  List<SleepEntry> _entries = const [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final start = DateTime(_year, 1, 1);
    final end = DateTime(_year, 12, 31);
    final entries =
        await widget.database.sleepEntriesBetween(start, end);

    final map = <DateTime, SleepEntry>{};
    for (final e in entries) {
      map[dateOnly(e.day)] = e;
    }

    if (!mounted) return;
    setState(() {
      _entries = entries;
      _byDay = map;
      _loaded = true;
    });
  }

  void _setYear(int year) {
    setState(() => _year = year);
    _load();
  }

  void _handleSaved() => _load();

  Future<void> _editDay(DateTime day) async {
    await showBlockFormSheet(
      context,
      title: context.l10n.newNight,
      form: SleepForm(
        database: widget.database,
        day: day,
        onSaved: _handleSaved,
      ),
    );
  }

  double _durationHours(SleepEntry e) => sleepDurationMinutes(e) / 60;

  List<BlockStat> _stats(AppLocalizations l10n) {
    final avg = sleepAverages7d(
      _entries,
      through: lastCompleteNight(DateTime.now()),
    );

    if (avg == null) {
      return [
        BlockStat(
          label: l10n.avgSleep7d,
          value: l10n.noData,
          icon: Icons.schedule_outlined,
        ),
        BlockStat(
          label: l10n.avgBedtime7d,
          value: l10n.noData,
          icon: Icons.bedtime_outlined,
        ),
        BlockStat(
          label: l10n.avgFallAsleep7d,
          value: l10n.noData,
          icon: Icons.nights_stay_outlined,
        ),
        BlockStat(
          label: l10n.avgFeeling7d,
          value: l10n.noData,
          icon: Icons.sentiment_satisfied_alt_outlined,
        ),
      ];
    }

    return [
      BlockStat(
        label: l10n.avgSleep7d,
        value: formatDuration(avg.durationMinutes),
        icon: Icons.schedule_outlined,
      ),
      BlockStat(
        label: l10n.avgBedtime7d,
        value: formatTime(avg.bedtime),
        icon: Icons.bedtime_outlined,
      ),
      BlockStat(
        label: l10n.avgFallAsleep7d,
        value: '${avg.fallAsleep} ${l10n.minutesUnit}',
        icon: Icons.nights_stay_outlined,
      ),
      BlockStat(
        label: l10n.avgFeeling7d,
        value: '${formatNumber(avg.feeling)} / 5',
        icon: Icons.sentiment_satisfied_alt_outlined,
      ),
    ];
  }

  Widget _chart() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.noEntryYear(_year),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ),
        YearCalendar(
          year: _year,
          dayColor: (day) {
            final entry = _byDay[day];
            return entry == null
                ? null
                : AppColors.sleepColorFor(_durationHours(entry));
          },
          onDayTap: _editDay,
          onYearChanged: _setYear,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _SleepLegend(color: AppColors.sleepRed, label: '< 6 h'),
              _SleepLegend(color: AppColors.sleepOrange, label: '6–7 h'),
              _SleepLegend(color: AppColors.sleepLightGreen, label: '7–8 h'),
              _SleepLegend(color: AppColors.sleepDarkGreen, label: '8–9 h'),
              _SleepLegend(color: AppColors.sleepYellow, label: '> 9 h'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _scheduleChart() {
    final l10n = context.l10n;
    return ChartCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.sleepScheduleTitle,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 8),
          SleepScheduleChart(
            entries: _byDay,
            // Les traits du planning utilisent la couleur du thème, pas les
            // teintes de durée du calendrier annuel.
            colorFor: (entry) => AppColors.primary,
            locale: l10n.localeName,
            today: lastCompleteNight(DateTime.now()),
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
        appBar: AppBar(title: Text(l10n.sleepTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return BlockPage(
      title: l10n.sleepTitle,
      chart: _chart(),
      stats: _stats(l10n),
      // La page doit defiler : sur un ecran compact, le calendrier annuel,
      // les statistiques et le graphique de regularite ne tiennent pas dans
      // la fenetre, et le graphique de regularite etait hors d'atteinte.
      footerWidget: _scheduleChart(),
      form: SleepForm(
        database: widget.database,
        day: lastCompleteNight(DateTime.now()),
        onSaved: _handleSaved,
      ),
    );
  }
}

/// Formulaire de saisie/modification d'une nuit (distincte par jour).
class SleepForm extends StatefulWidget {
  const SleepForm({
    super.key,
    required this.database,
    required this.day,
    required this.onSaved,
    this.initialBedtime,
    this.initialWakeTime,
  });

  final AppDatabase database;
  final DateTime day;
  final VoidCallback onSaved;
  final TimeOfDay? initialBedtime;
  final TimeOfDay? initialWakeTime;

  @override
  State<SleepForm> createState() => _SleepFormState();
}

class _SleepFormState extends State<SleepForm> {
  late DateTime _day;
  late Future<SleepEntry?> _entryFuture;

  @override
  void initState() {
    super.initState();
    _day = widget.day;
    _entryFuture = widget.database.getSleepEntryForDay(_day);
  }

  void _selectDate(DateTime day) {
    setState(() {
      _day = day;
      _entryFuture = widget.database.getSleepEntryForDay(day);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SleepEntry?>(
      future: _entryFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Text(
            context.l10n.loadError(snapshot.error ?? ''),
            style: TextStyle(color: AppColors.error),
          );
        }
        return _SleepFields(
          database: widget.database,
          day: _day,
          initial: snapshot.data,
          initialBedtime: widget.initialBedtime,
          initialWakeTime: widget.initialWakeTime,
          onSaved: widget.onSaved,
          onDayChanged: _selectDate,
        );
      },
    );
  }
}

class _SleepFields extends StatefulWidget {
  const _SleepFields({
    required this.database,
    required this.day,
    required this.initial,
    this.initialBedtime,
    this.initialWakeTime,
    required this.onSaved,
    required this.onDayChanged,
  });

  final AppDatabase database;
  final DateTime day;
  final SleepEntry? initial;
  final TimeOfDay? initialBedtime;
  final TimeOfDay? initialWakeTime;
  final VoidCallback onSaved;
  final ValueChanged<DateTime> onDayChanged;

  @override
  State<_SleepFields> createState() => _SleepFieldsState();
}

class _SleepFieldsState extends State<_SleepFields> {
  late TimeOfDay _bedtime;
  late TimeOfDay _sleepTime;
  late TimeOfDay _wakeTime;
  late int _feeling;
  bool _saving = false;

  static TimeOfDay _timeOf(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

  @override
  void initState() {
    super.initState();
    _loadFields();
  }

  /// Remplit les champs depuis l'entrée du jour affiché, ou les valeurs par
  /// défaut (et l'éventuelle heure préremplie « Maintenant ») si la nuit n'est
  /// pas encore saisie.
  void _loadFields() {
    final e = widget.initial;
    final nowBedtime = widget.initialBedtime;
    if (nowBedtime != null) {
      _bedtime = nowBedtime;
      final sleepMinutes =
          (nowBedtime.hour * 60 + nowBedtime.minute + 15) % (24 * 60);
      _sleepTime = e == null ? _timeOf(sleepMinutes) : _timeOf(e.sleepTime);
    } else {
      _bedtime = e == null
          ? const TimeOfDay(hour: 23, minute: 0)
          : _timeOf(e.bedtime);
      _sleepTime = e == null
          ? const TimeOfDay(hour: 23, minute: 15)
          : _timeOf(e.sleepTime);
    }
    _wakeTime = widget.initialWakeTime ??
        (e == null
            ? const TimeOfDay(hour: 7, minute: 0)
            : _timeOf(e.wakeTime));
    _feeling = e?.feeling ?? 3;
  }

  Future<void> _pickTime(
    TimeOfDay current,
    ValueChanged<TimeOfDay> onChanged,
  ) async {
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked != null) onChanged(picked);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.day,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) widget.onDayChanged(picked);
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);

    await widget.database.upsertSleepEntry(
      day: widget.day,
      bedtime: _bedtime.hour * 60 + _bedtime.minute,
      sleepTime: _sleepTime.hour * 60 + _sleepTime.minute,
      wakeTime: _wakeTime.hour * 60 + _wakeTime.minute,
      feeling: _feeling,
    );

    widget.onSaved();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.sleepSaved(formatDate(widget.day)))),
    );
  }

  Future<void> _delete() async {
    final e = widget.initial;
    if (e == null || _saving) return;
    setState(() => _saving = true);

    await widget.database.deleteSleepEntry(e.id);
    widget.onSaved();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.sleepEntryDeleted(formatDate(widget.day))),
      ),
    );
  }

  Widget _timeField(
    String label,
    IconData icon,
    TimeOfDay value,
    ValueChanged<TimeOfDay> onChanged,
  ) {
    return OutlinedButton.icon(
      onPressed: () => _pickTime(value, onChanged),
      icon: Icon(icon, size: 18),
      label: Text(
        '$label : ${formatTime(value.hour * 60 + value.minute)}',
        style: TextStyle(color: AppColors.textPrimary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_month_outlined, size: 18),
          label: Text(l10n.nightOf(formatDate(widget.day))),
        ),
        const SizedBox(height: 16),
        _timeField(l10n.bedtimeField, Icons.bedtime, _bedtime,
            (t) => setState(() => _bedtime = t)),
        const SizedBox(height: 10),
        _timeField(l10n.fallAsleepField, Icons.nights_stay, _sleepTime,
            (t) => setState(() => _sleepTime = t)),
        const SizedBox(height: 10),
        _timeField(l10n.wakeTimeField, Icons.wb_sunny, _wakeTime,
            (t) => setState(() => _wakeTime = t)),
        const SizedBox(height: 16),
        Text(
          l10n.wakeFeeling,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (var i = 1; i <= 5; i++)
              ChoiceChip(
                label: Text('$i'),
                selected: _feeling == i,
                showCheckmark: false,
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.primaryContainer,
                labelStyle: TextStyle(
                  color: _feeling == i
                      ? AppColors.onPrimaryContainer
                      : AppColors.textPrimary,
                ),
                onSelected: (_) => setState(() => _feeling = i),
              ),
          ],
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? l10n.saving : l10n.save),
        ),
        if (widget.initial != null) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _saving ? null : _delete,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: BorderSide(color: AppColors.error),
            ),
            child: Text(l10n.deleteSleepEntry),
          ),
        ],
      ],
    );
  }
}

class _SleepLegend extends StatelessWidget {
  const _SleepLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}