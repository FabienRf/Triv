import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/database/app_database.dart';
import '../../l10n/l10n.dart';

/// Feuille de réglage des objectifs journaliers (calories + macronutriments).
Future<void> showDailyGoalsSheet(
  BuildContext context, {
  required AppDatabase database,
  VoidCallback? onChanged,
}) async {
  final goals = await database.dailyGoalsRow();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => DailyGoalsSheet(
      database: database,
      initial: goals,
      onChanged: onChanged,
    ),
  );
}

class DailyGoalsSheet extends StatefulWidget {
  const DailyGoalsSheet({
    super.key,
    required this.database,
    this.initial,
    this.onChanged,
  });

  final AppDatabase database;
  final DailyGoal? initial;
  final VoidCallback? onChanged;

  @override
  State<DailyGoalsSheet> createState() => _DailyGoalsSheetState();
}

class _DailyGoalsSheetState extends State<DailyGoalsSheet> {
  final TextEditingController _calories = TextEditingController();
  final TextEditingController _protein = TextEditingController();
  final TextEditingController _fat = TextEditingController();
  final TextEditingController _carbs = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final g = widget.initial;
    _calories.text = (g?.calories ?? 2000).toStringAsFixed(0);
    _protein.text = (g?.protein ?? 120).toStringAsFixed(0);
    _fat.text = (g?.fat ?? 70).toStringAsFixed(0);
    _carbs.text = (g?.carbs ?? 250).toStringAsFixed(0);
  }

  @override
  void dispose() {
    _calories.dispose();
    _protein.dispose();
    _fat.dispose();
    _carbs.dispose();
    super.dispose();
  }

  double _num(String text, double fallback) =>
      double.tryParse(text.trim().replaceAll(',', '.')) ?? fallback;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    await widget.database.setDailyGoals(
      calories: _num(_calories.text, 2000),
      protein: _num(_protein.text, 120),
      fat: _num(_fat.text, 70),
      carbs: _num(_carbs.text, 250),
    );
    widget.onChanged?.call();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.goalsSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    Widget field(TextEditingController controller, String label) {
      return SizedBox(
        width: 110,
        child: TextField(
          controller: controller,
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            labelText: label,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.dailyGoals,
            style: textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.goalsHint,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              field(_calories, l10n.caloriesField),
              field(_protein, l10n.proteinGrams),
              field(_fat, l10n.fatGrams),
              field(_carbs, l10n.carbsGrams),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? l10n.saving : l10n.save),
          ),
        ],
      ),
    );
  }
}