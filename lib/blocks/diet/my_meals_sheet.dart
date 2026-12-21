import 'package:flutter/material.dart';

import '../../core/l10n/food_names_fr.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../data/database/app_database.dart';
import '../../l10n/l10n.dart';
import 'add_meal_sheet.dart';
import 'diet_utils.dart';

/// Ouvre la feuille « Mes repas » listant les modèles réutilisables.
///
/// En mode sélection (`pickMode: true`), retourne le [MealTemplateWithItems]
/// choisi sans ouvrir de nouvelle page. Sinon, permet d'utiliser un modèle
/// pour créer un repas sur [day], ou de créer/modifier/supprimer des modèles.
Future<MealTemplateWithItems?> showMyMealsSheet(
  BuildContext context, {
  required AppDatabase database,
  required DateTime day,
  VoidCallback? onMealSaved,
  bool pickMode = false,
}) {
  return showModalBottomSheet<MealTemplateWithItems>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => _MyMealsSheet(
      database: database,
      day: day,
      onMealSaved: onMealSaved,
      pickMode: pickMode,
    ),
  );
}

class _MyMealsSheet extends StatefulWidget {
  const _MyMealsSheet({
    required this.database,
    required this.day,
    this.onMealSaved,
    required this.pickMode,
  });

  final AppDatabase database;
  final DateTime day;
  final VoidCallback? onMealSaved;
  final bool pickMode;

  @override
  State<_MyMealsSheet> createState() => _MyMealsSheetState();
}

class _MyMealsSheetState extends State<_MyMealsSheet> {
  List<MealTemplateWithItems> _templates = const [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final templates = await widget.database.allMealTemplatesDetailed();
    if (!mounted) return;
    setState(() {
      _templates = templates;
      _loaded = true;
    });
  }

  Future<void> _createTemplate() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddMealPage(
          database: widget.database,
          day: widget.day,
          templateMode: true,
          onChanged: _load,
        ),
      ),
    );
  }

  Future<void> _editTemplate(MealTemplateWithItems tpl) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddMealPage(
          database: widget.database,
          day: widget.day,
          templateMode: true,
          editingTemplate: tpl,
          onChanged: _load,
        ),
      ),
    );
  }

  Future<void> _deleteTemplate(MealTemplateWithItems tpl) async {
    await widget.database.deleteMealTemplate(tpl.template.id);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.templateDeleted)),
    );
  }

  void _useTemplate(MealTemplateWithItems tpl) {
    if (widget.pickMode) {
      Navigator.of(context).pop(tpl);
      return;
    }
    Navigator.of(context).pop();
    showAddMealPage(
      context,
      database: widget.database,
      day: widget.day,
      initialTemplate: tpl,
      onChanged: widget.onMealSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.myMeals,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _createTemplate,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l10n.createMyMeal),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!_loaded)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_templates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Text(
                  l10n.noMyMeals,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _templates.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final tpl = _templates[index];
                    final type = MealType.fromDb(tpl.template.type);
                    final summary = tpl.items
                        .map((e) => foodNameLocalized(e.food.name, e.food.nameFr))
                        .join(', ');
                    return Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                        onTap: () => _useTemplate(tpl),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                tpl.template.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${formatNumber(tpl.kcal)} kcal',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${mealTypeLabel(type, l10n)}'
                            '${summary.isEmpty ? '' : ' · $summary'}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => _editTemplate(tpl),
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              tooltip: l10n.edit,
                              visualDensity: VisualDensity.compact,
                            ),
                            IconButton(
                              onPressed: () => _deleteTemplate(tpl),
                              icon: Icon(
                                Icons.delete_outline,
                                size: 20,
                                color: AppColors.error,
                              ),
                              tooltip: l10n.delete,
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
