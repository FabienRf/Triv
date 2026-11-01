import 'package:flutter/material.dart';

import '../../core/models/period.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../data/database/app_database.dart';
import '../../l10n/l10n.dart';

/// Formulaire de création / modification / suppression de l'objectif de poids.
class GoalForm extends StatefulWidget {
  const GoalForm({
    super.key,
    required this.database,
    required this.onSaved,
    this.goal,
    this.currentWeight,
  });

  final AppDatabase database;
  final VoidCallback onSaved;
  final WeightGoalData? goal;
  final double? currentWeight;

  @override
  State<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<GoalForm> {
  late final TextEditingController _targetController;
  late final TextEditingController _startController;
  DateTime _startDate = DateTime(2000);
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final goal = widget.goal;
    _targetController = TextEditingController(
      text: goal == null ? '' : goal.targetWeight.toStringAsFixed(1),
    );
    final start = goal?.startingWeight ?? widget.currentWeight;
    _startController = TextEditingController(
      text: start == null ? '' : start.toStringAsFixed(1),
    );
    _startDate = dateOnly(goal?.startDate ?? DateTime.now());
  }

  @override
  void dispose() {
    _targetController.dispose();
    _startController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _save() async {
    final target = double.tryParse(_targetController.text.trim().replaceAll(',', '.'));
    final start = double.tryParse(_startController.text.trim().replaceAll(',', '.'));
    if (target == null || target <= 0 || start == null || start <= 0) {
      setState(() => _error = context.l10n.validGoalError);
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);

    await widget.database.setWeightGoal(
      targetWeight: target,
      startDate: _startDate,
      startingWeight: start,
    );
    widget.onSaved();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.weightGoalSaved)));
  }

  Future<void> _delete() async {
    if (_saving) return;
    setState(() => _saving = true);

    await widget.database.deleteWeightGoal();
    widget.onSaved();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.weightGoalDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _targetController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.goalWeightField,
            prefixIcon: const Icon(Icons.flag_outlined),
            errorText: _error,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _startController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.startWeightField,
            prefixIcon: const Icon(Icons.start),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_month_outlined, size: 18),
          label: Text(l10n.startDateLabel(formatDate(_startDate))),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? l10n.saving : l10n.save),
        ),
        if (widget.goal != null) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _saving ? null : _delete,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: BorderSide(color: AppColors.error),
            ),
            child: Text(l10n.deleteGoal),
          ),
        ],
      ],
    );
  }
}