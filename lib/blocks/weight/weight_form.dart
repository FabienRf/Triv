import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../data/database/app_database.dart';
import '../../l10n/l10n.dart';

/// Formulaire de saisie/modification d'une pesée (une par jour).
class WeightForm extends StatefulWidget {
  const WeightForm({
    super.key,
    required this.database,
    required this.day,
    required this.onSaved,
  });

  final AppDatabase database;
  final DateTime day;
  final VoidCallback onSaved;

  @override
  State<WeightForm> createState() => _WeightFormState();
}

class _WeightFormState extends State<WeightForm> {
  DateTime _day = DateTime(2000);
  late Future<WeightEntry?> _entryFuture;

  @override
  void initState() {
    super.initState();
    _day = widget.day;
    _entryFuture = widget.database.weightEntryForDay(_day);
  }

  void _selectDate(DateTime day) {
    setState(() {
      _day = day;
      _entryFuture = widget.database.weightEntryForDay(day);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<WeightEntry?>(
      future: _entryFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Text(
            context.l10n.loadError(snapshot.error ?? ''),
            style: TextStyle(color: AppColors.error),
          );
        }
        return _WeightFields(
          database: widget.database,
          day: _day,
          initial: snapshot.data,
          onSaved: widget.onSaved,
          onDayChanged: _selectDate,
        );
      },
    );
  }
}

class _WeightFields extends StatefulWidget {
  const _WeightFields({
    required this.database,
    required this.day,
    required this.initial,
    required this.onSaved,
    required this.onDayChanged,
  });

  final AppDatabase database;
  final DateTime day;
  final WeightEntry? initial;
  final VoidCallback onSaved;
  final ValueChanged<DateTime> onDayChanged;

  @override
  State<_WeightFields> createState() => _WeightFieldsState();
}

class _WeightFieldsState extends State<_WeightFields> {
  late final TextEditingController _controller;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial?.weightKg;
    _controller = TextEditingController(
      text: initial == null ? '' : initial.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
    final text = _controller.text.trim().replaceAll(',', '.');
    final weight = double.tryParse(text);
    if (weight == null || weight <= 0 || weight > 300) {
      setState(() => _error = context.l10n.validWeightError);
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);

    await widget.database.upsertWeightEntry(day: widget.day, weightKg: weight);
    widget.onSaved();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.weighInSaved(formatDate(widget.day)))),
    );
  }

  Future<void> _delete() async {
    final e = widget.initial;
    if (e == null || _saving) return;
    setState(() => _saving = true);

    await widget.database.deleteWeightEntry(e.id);
    widget.onSaved();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.weighInDeleted(formatDate(widget.day))),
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
        TextField(
          controller: _controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.weightField,
            prefixIcon: const Icon(Icons.monitor_weight_outlined),
            errorText: _error,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_month_outlined, size: 18),
          label: Text(l10n.weighInDateLabel(formatDate(widget.day))),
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
            child: Text(l10n.deleteWeighIn),
          ),
        ],
      ],
    );
  }
}