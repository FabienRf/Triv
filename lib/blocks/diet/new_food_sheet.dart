import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/database/app_database.dart';
import '../../l10n/l10n.dart';

/// Feuille de création d'un aliment réutilisable (ajouté à la base `foods`).
Future<Food?> showNewFoodSheet(
  BuildContext context, {
  required AppDatabase database,
}) {
  return showModalBottomSheet<Food>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => NewFoodSheet(database: database),
  );
}

class NewFoodSheet extends StatefulWidget {
  const NewFoodSheet({super.key, required this.database});

  final AppDatabase database;

  @override
  State<NewFoodSheet> createState() => _NewFoodSheetState();
}

class _NewFoodSheetState extends State<NewFoodSheet> {
  final TextEditingController _nameFr = TextEditingController();
  final TextEditingController _nameEn = TextEditingController();
  final TextEditingController _serving = TextEditingController();
  final TextEditingController _calories = TextEditingController();
  final TextEditingController _protein = TextEditingController();
  final TextEditingController _fat = TextEditingController();
  final TextEditingController _carbs = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameFr.dispose();
    _nameEn.dispose();
    _serving.dispose();
    _calories.dispose();
    _protein.dispose();
    _fat.dispose();
    _carbs.dispose();
    super.dispose();
  }

  double? _num(String text) {
    final v = double.tryParse(text.trim().replaceAll(',', '.'));
    return (v == null || v.isNaN) ? null : v;
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = context.l10n;
    final nameFr = _nameFr.text.trim();
    final nameEn = _nameEn.text.trim();
    final calories = _num(_calories.text);
    final protein = _num(_protein.text);
    final fat = _num(_fat.text);
    final carbs = _num(_carbs.text);
    if (nameFr.isEmpty && nameEn.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.nameAtLeastOne)),
      );
      return;
    }
    if (calories == null ||
        calories < 0 ||
        protein == null ||
        protein < 0 ||
        fat == null ||
        fat < 0 ||
        carbs == null ||
        carbs < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.invalidFoodValues)),
      );
      return;
    }
    setState(() => _saving = true);
    final food = await widget.database.addFood(
      name: nameEn.isEmpty ? nameFr : nameEn,
      nameFr: nameFr.isEmpty ? null : nameFr,
      calories: calories,
      protein: protein,
      fat: fat,
      carbs: carbs,
      servingSize: _serving.text.trim().isEmpty
          ? null
          : _serving.text.trim(),
    );
    if (!mounted) return;
    Navigator.of(context).pop(food);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    Widget field(TextEditingController controller, String label,
        {TextInputType? keyboard, bool last = false}) {
      return Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 10),
        child: TextField(
          controller: controller,
          keyboardType: keyboard,
          decoration: InputDecoration(labelText: label),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.paddingOf(context).bottom +
            24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.newFoodTitle,
            style: textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          field(_nameFr, l10n.nameFrField),
          field(_nameEn, l10n.nameEnField),
          field(_serving, l10n.servingSizeField),
          Row(
            children: [
              Expanded(
                child: field(
                  _calories,
                  l10n.caloriesField,
                  keyboard: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: field(
                  _protein,
                  l10n.proteinGrams,
                  keyboard: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: field(
                  _fat,
                  l10n.fatGrams,
                  keyboard: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: field(
                  _carbs,
                  l10n.carbsGrams,
                  keyboard: const TextInputType.numberWithOptions(decimal: true),
                  last: true,
                ),
              ),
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