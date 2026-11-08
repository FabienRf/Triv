import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/database/app_database.dart';
import '../../l10n/l10n.dart';

/// Feuille de création / modification d'un aliment réutilisable (ajouté à la
/// base `foods`). Toutes les valeurs nutritionnelles sont exprimées pour une
/// base standard de 100 g : le champ « portion » a été supprimé.
Future<Food?> showNewFoodSheet(
  BuildContext context, {
  required AppDatabase database,
  Food? food,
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
    builder: (context) => NewFoodSheet(database: database, food: food),
  );
}

class NewFoodSheet extends StatefulWidget {
  const NewFoodSheet({super.key, required this.database, this.food});

  final AppDatabase database;

  /// Aliment à modifier, ou `null` pour en créer un nouveau.
  final Food? food;

  @override
  State<NewFoodSheet> createState() => _NewFoodSheetState();
}

class _NewFoodSheetState extends State<NewFoodSheet> {
  final TextEditingController _nameFr = TextEditingController();
  final TextEditingController _nameEn = TextEditingController();
  final TextEditingController _calories = TextEditingController();
  final TextEditingController _protein = TextEditingController();
  final TextEditingController _fat = TextEditingController();
  final TextEditingController _carbs = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final food = widget.food;
    if (food != null) {
      _nameFr.text = food.nameFr ?? '';
      _nameEn.text = food.name;
      _calories.text = food.calories.toString();
      _protein.text = food.protein.toString();
      _fat.text = food.fat.toString();
      _carbs.text = food.carbs.toString();
    }
  }

  @override
  void dispose() {
    _nameFr.dispose();
    _nameEn.dispose();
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
    final name = nameEn.isEmpty ? nameFr : nameEn;
    final foodNameFr = nameFr.isEmpty ? null : nameFr;

    Food? saved;
    if (widget.food != null) {
      await widget.database.updateFood(
        id: widget.food!.id,
        name: name,
        nameFr: foodNameFr,
        calories: calories,
        protein: protein,
        fat: fat,
        carbs: carbs,
      );
      saved = Food(
        id: widget.food!.id,
        name: name,
        nameFr: foodNameFr,
        calories: calories,
        protein: protein,
        fat: fat,
        carbs: carbs,
        servingSize: null,
        createdAt: widget.food!.createdAt,
      );
    } else {
      saved = await widget.database.addFood(
        name: name,
        nameFr: foodNameFr,
        calories: calories,
        protein: protein,
        fat: fat,
        carbs: carbs,
      );
    }
    if (!mounted || saved == null) return;
    Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final isEditing = widget.food != null;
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
            isEditing ? l10n.editFoodTitle : l10n.newFoodTitle,
            style: textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          field(_nameFr, l10n.nameFrField),
          field(_nameEn, l10n.nameEnField),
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
