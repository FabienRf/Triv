import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/l10n/food_names_fr.dart';
import '../../core/models/period.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../data/database/app_database.dart';
import '../../l10n/l10n.dart';
import 'diet_utils.dart';
import 'diet_widgets.dart';
import 'my_meals_sheet.dart';
import 'new_food_sheet.dart';

/// Pleine page d'ajout / d'édition d'un repas.
///
/// Compose un repas à partir d'aliments sauvegardés (recherche + quantités),
/// calcule les totaux en direct puis enregistre dans `meals` / `meal_items`.
Future<void> showAddMealPage(
  BuildContext context, {
  required AppDatabase database,
  required DateTime day,
  MealWithItems? meal,
  MealTemplateWithItems? initialTemplate,
  VoidCallback? onChanged,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => AddMealPage(
        database: database,
        day: day,
        meal: meal,
        initialTemplate: initialTemplate,
        onChanged: onChanged,
      ),
    ),
  );
}

/// Nombre de grammes affiché pour `quantity` (référence : 100 g / portion).
String gramsText(double quantity) => (quantity * 100).round().toString();

/// Quantité (en portions) correspondant à un poids personnalisé en grammes.
double gramsToQuantity(double grams) => (grams / 100.0).clamp(0.01, 100.0);

/// Entrée d'un aliment choisi dans le repas en cours de composition.
class _SelectedItem {
  _SelectedItem({
    required this.food,
    required this.quantity,
    required this.controller,
  });

  Food food;
  double quantity;
  final TextEditingController controller; // champ « grammes »
}

class AddMealPage extends StatefulWidget {
  const AddMealPage({
    super.key,
    required this.database,
    required this.day,
    this.meal,
    this.initialTemplate,
    this.templateMode = false,
    this.editingTemplate,
    this.onChanged,
  });

  final AppDatabase database;
  final DateTime day;
  final MealWithItems? meal;
  final MealTemplateWithItems? initialTemplate;
  final bool templateMode;
  final MealTemplateWithItems? editingTemplate;
  final VoidCallback? onChanged;

  @override
  State<AddMealPage> createState() => _AddMealPageState();
}

class _AddMealPageState extends State<AddMealPage> {
  late MealType _type;
  late DateTime _day;
  late TimeOfDay _time;
  String _search = '';
  List<Food> _foods = const [];
  List<Food> _favorites = const [];
  List<Food> _recents = const [];
  List<Food> _base = const [];
  final Map<int, _SelectedItem> _selected = {};
  bool _loaded = false;
  bool _saving = false;
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _templateNameController = TextEditingController();

  bool get _isEditing => widget.meal != null;
  bool get _isTemplateMode =>
      widget.templateMode || widget.editingTemplate != null;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final tpl = widget.editingTemplate ?? widget.initialTemplate;
    _type = widget.meal != null
        ? MealType.fromDb(widget.meal!.meal.type)
        : tpl != null
            ? MealType.fromDb(tpl.template.type)
            : MealType.breakfast;
    if (widget.editingTemplate != null) {
      _templateNameController.text = widget.editingTemplate!.template.name;
    }
    _day = dateOnly(widget.day);
    _time = TimeOfDay(hour: now.hour, minute: now.minute);
    _init();
  }

  void _applyTemplate(MealTemplateWithItems tpl) {
    for (final item in _selected.values) {
      item.controller.dispose();
    }
    _selected.clear();
    _type = MealType.fromDb(tpl.template.type);
    for (final entry in tpl.items) {
      _selected[entry.food.id] = _SelectedItem(
        food: entry.food,
        quantity: entry.item.quantity,
        controller: TextEditingController(
          text: gramsText(entry.item.quantity),
        ),
      );
    }
  }

  Future<void> _init() async {
    await _refreshFoods();
    if (widget.meal != null) {
      final m = widget.meal!;
      final timeParts = m.meal.time.split(':');
      if (timeParts.length == 2) {
        _time = TimeOfDay(
          hour: int.tryParse(timeParts[0]) ?? _time.hour,
          minute: int.tryParse(timeParts[1]) ?? _time.minute,
        );
      }
      for (final item in m.items) {
        final quantity = item.item.quantity;
        _selected[item.food.id] = _SelectedItem(
          food: item.food,
          quantity: quantity,
          controller: TextEditingController(text: gramsText(quantity)),
        );
      }
    } else if (widget.editingTemplate != null) {
      _applyTemplate(widget.editingTemplate!);
    } else if (widget.initialTemplate != null) {
      _applyTemplate(widget.initialTemplate!);
    }
    if (!mounted) return;
    setState(() => _loaded = true);
  }

  Future<void> _refreshFoods() async {
    final q = _search.trim();
    if (q.length >= 2) {
      // Recherche texte : on affiche l'ensemble des aliments correspondants.
      final foods = await widget.database.searchFoods(q);
      if (!mounted) return;
      setState(() {
        _foods = foods;
        _favorites = const [];
        _recents = const [];
      });
      return;
    }

    // Par defaut : seulement les favoris (10 derniers jours) et les recents
    // (20 derniers aliments utilises), sans la liste complete.
    final favorites = await widget.database.favoriteFoods(days: 10, limit: 10);
    final recents = await widget.database.recentFoods(limit: 20);
    final favIds = favorites.map((f) => f.id).toSet();
    final newRecents =
        recents.where((f) => !favIds.contains(f.id)).toList();

    // Aucun historique : on propose les aliments classiques de base
    // (lait, oeuf, pain, ...) en attendant les premiers repas.
    if (favorites.isEmpty && recents.isEmpty) {
      _base = await widget.database.baseFoods();
    } else {
      _base = const [];
    }

    if (!mounted) return;
    setState(() {
      _foods = const [];
      _favorites = favorites;
      _recents = newRecents;
    });
  }

  void _onSearchChanged(String value) {
    _search = value.trim();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), _refreshFoods);
  }

  void _addItem(Food food) {
    setState(() {
      final existing = _selected[food.id];
      if (existing != null) {
        existing.quantity = (existing.quantity + 1).clamp(0.25, 100.0);
        existing.controller.text = gramsText(existing.quantity);
      } else {
        _selected[food.id] = _SelectedItem(
          food: food,
          quantity: 1,
          controller: TextEditingController(text: gramsText(1)),
        );
      }
    });
  }

  void _changeQuantity(int foodId, double delta) {
    setState(() {
      final item = _selected[foodId];
      if (item == null) return;
      item.quantity = (item.quantity + delta).clamp(0.25, 100.0);
      item.controller.text = gramsText(item.quantity);
    });
  }

  void _changeGrams(int foodId, String text) {
    final grams = double.tryParse(text.trim().replaceAll(',', '.'));
    if (grams == null || grams.isNaN) return;
    setState(() {
      final item = _selected[foodId];
      if (item == null) return;
      item.quantity = gramsToQuantity(grams);
    });
  }

  void _removeItem(int foodId) {
    final item = _selected[foodId];
    item?.controller.dispose();
    setState(() => _selected.remove(foodId));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() => _day = dateOnly(picked));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) {
      setState(() => _time = picked);
    }
  }

  double get _kcal =>
      _selected.values.fold(0, (s, e) => s + e.food.calories * e.quantity);
  double get _protein =>
      _selected.values.fold(0, (s, e) => s + e.food.protein * e.quantity);
  double get _fat =>
      _selected.values.fold(0, (s, e) => s + e.food.fat * e.quantity);
  double get _carbs =>
      _selected.values.fold(0, (s, e) => s + e.food.carbs * e.quantity);

  Future<void> _save() async {
    if (_selected.isEmpty || _saving) return;
    if (_isTemplateMode) {
      await _saveTemplate();
      return;
    }
    setState(() => _saving = true);
    final time = '${_time.hour.toString().padLeft(2, '0')}:'
        '${_time.minute.toString().padLeft(2, '0')}';
    try {
      await widget.database.saveMeal(
        id: widget.meal?.meal.id,
        day: _day,
        type: _type.dbValue,
        time: time,
        items: [
          for (final e in _selected.values) (food: e.food, quantity: e.quantity),
        ],
      );
      widget.onChanged?.call();
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      final l10n = context.l10n;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? l10n.mealModified(mealTypeLabel(_type, l10n).toLowerCase())
                : l10n.mealAdded(mealTypeLabel(_type, l10n).toLowerCase()),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveTemplate() async {
    final name = _templateNameController.text.trim();
    if (name.isEmpty) return;
    setState(() => _saving = true);
    try {
      await widget.database.saveMealTemplate(
        id: widget.editingTemplate?.template.id,
        name: name,
        type: _type.dbValue,
        items: [
          for (final e in _selected.values) (food: e.food, quantity: e.quantity),
        ],
      );
      widget.onChanged?.call();
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final l10n = context.l10n;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.templateSaved(name))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickTemplate() async {
    final tpl = await showMyMealsSheet(
      context,
      database: widget.database,
      day: _day,
      pickMode: true,
    );
    if (tpl == null || !mounted) return;
    setState(() => _applyTemplate(tpl));
  }

  Future<void> _saveCurrentAsTemplate() async {
    if (_selected.isEmpty) return;
    final l10n = context.l10n;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.saveAsTemplate),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.mealTemplateName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogCtx).pop(controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty || !mounted) return;
    await widget.database.saveMealTemplate(
      name: name,
      type: _type.dbValue,
      items: [
        for (final e in _selected.values) (food: e.food, quantity: e.quantity),
      ],
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.templateSaved(name))),
    );
  }

  Future<void> _delete() async {
    final meal = widget.meal;
    if (meal == null || _saving) return;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteMealQuestion),
        content: Text(
          '${mealTypeLabel(MealType.fromDb(meal.meal.type), l10n)} · '
          '${formatMealTime(meal.meal.time)} — ${formatNumber(meal.kcal)} kcal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _saving = true);
    await widget.database.deleteMeal(meal.meal.id);
    widget.onChanged?.call();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(context.l10n.mealDeleted)));
  }

  Future<void> _openNewFood() async {
    final food = await showNewFoodSheet(context, database: widget.database);
    if (food == null || !mounted) return;
    _addItem(food);
    _searchController.clear();
    _search = '';
    await _refreshFoods();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _templateNameController.dispose();
    for (final item in _selected.values) {
      item.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isTemplateMode
              ? (widget.editingTemplate != null
                  ? l10n.editMyMeal
                  : l10n.createMyMeal)
              : (_isEditing ? l10n.editMealTitle : l10n.addMealTitle),
        ),
        actions: [
          if (!_isTemplateMode) ...[
            IconButton(
              onPressed: _saving ? null : _pickTemplate,
              icon: const Icon(Icons.bookmarks_outlined),
              tooltip: l10n.myMeals,
            ),
            if (_selected.isNotEmpty)
              IconButton(
                onPressed: _saving ? null : _saveCurrentAsTemplate,
                icon: const Icon(Icons.bookmark_add_outlined),
                tooltip: l10n.saveAsTemplate,
              ),
          ],
          if (_isEditing)
            IconButton(
              onPressed: _saving ? null : _delete,
              icon: const Icon(Icons.delete_outline),
              color: AppColors.error,
              tooltip: l10n.deleteMealButton,
            ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 4.1 Nom du modèle OU Date tappable + heure
                    if (_isTemplateMode)
                      TextField(
                        controller: _templateNameController,
                        decoration: InputDecoration(
                          labelText: l10n.mealTemplateName,
                          prefixIcon: const Icon(Icons.bookmark_outline),
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickDate,
                              icon: const Icon(
                                Icons.calendar_month_outlined,
                                size: 18,
                              ),
                              label: Text(
                                _day == dateOnly(DateTime.now())
                                    ? l10n.todayDash(formatDate(_day))
                                    : formatDate(_day),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: _pickTime,
                            icon: const Icon(Icons.access_time, size: 18),
                            label: Text(
                              formatTime(_time.hour * 60 + _time.minute),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 10),
                    // 4.2 Type de repas
                    DropdownButtonFormField<MealType>(
                      initialValue: _type,
                      decoration: InputDecoration(
                        labelText: l10n.mealTypeField,
                      ),
                      items: [
                        for (final type in MealType.values)
                          DropdownMenuItem(
                            value: type,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  mealTypeIcon(type),
                                  size: 18,
                                  color: mealTypeColor(type),
                                ),
                                const SizedBox(width: 8),
                                Text(mealTypeLabel(type, l10n)),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _type = value);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        labelText: l10n.searchFood,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: const Icon(Icons.filter_list, size: 18),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _openNewFood,
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        label: Text(l10n.newFood),
                      ),
                    ),
                    // 4.3 Aliments sélectionnés, sous la recherche
                    if (_selected.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      for (final entry in _selected.values) _itemRow(entry),
                    ],
                  ],
                ),
              ),
            ),
            // 4.4 Aliments : favoris/recents par defaut, recherche a partir
            // de 2 caracteres.
            if (!_loaded)
              const SliverToBoxAdapter(
                child: SizedBox(
                  height: 60,
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else if (_search.trim().length >= 2)
              _buildSearchResults()
            else
              _buildDefaultSections(),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
      // 4.5 Totaux en direct + enregistrer
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.outlineVariant),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MacroTotalsRow(
                  kcal: _kcal,
                  protein: _protein,
                  fat: _fat,
                  carbs: _carbs,
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: (_selected.isEmpty || _saving) ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(_saving ? l10n.saving : l10n.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    if (_foods.isEmpty) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        sliver: SliverToBoxAdapter(
          child: Text(
            l10n.noFoodFound,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.only(top: 4),
      sliver: SliverList.builder(
        itemCount: _foods.length,
        itemBuilder: (context, index) => _foodTile(_foods[index]),
      ),
    );
  }

  Widget _buildDefaultSections() {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final slivers = <Widget>[];

    if (_favorites.isNotEmpty) {
      slivers.add(_sectionHeader(l10n.sectionFavorites));
      slivers.add(SliverPadding(
        padding: const EdgeInsets.only(top: 4),
        sliver: SliverList.builder(
          itemCount: _favorites.length,
          itemBuilder: (context, index) => _foodTile(_favorites[index]),
        ),
      ));
    }

    if (_recents.isNotEmpty) {
      slivers.add(_sectionHeader(l10n.sectionRecents));
      slivers.add(SliverPadding(
        padding: const EdgeInsets.only(top: 4),
        sliver: SliverList.builder(
          itemCount: _recents.length,
          itemBuilder: (context, index) => _foodTile(_recents[index]),
        ),
      ));
    }

    // Aucun historique : section "Base" avec les aliments classiques.
    if (slivers.isEmpty && _base.isNotEmpty) {
      slivers.add(_sectionHeader(l10n.sectionBase));
      slivers.add(SliverPadding(
        padding: const EdgeInsets.only(top: 4),
        sliver: SliverList.builder(
          itemCount: _base.length,
          itemBuilder: (context, index) => _foodTile(_base[index]),
        ),
      ));
    }

    if (slivers.isEmpty) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        sliver: SliverToBoxAdapter(
          child: Text(
            l10n.noRecentFoods,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return SliverMainAxisGroup(slivers: slivers);
  }

  Widget _sectionHeader(String title) {
    final textTheme = Theme.of(context).textTheme;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      sliver: SliverToBoxAdapter(
        child: Text(
          title,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _foodTile(Food food) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final added = _selected.containsKey(food.id);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _addItem(food),
      onLongPress: () => _showFoodOptions(food),
      child: ListTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18),
        leading: CircleAvatar(
          radius: 15,
          backgroundColor: added
              ? AppColors.primaryContainer
              : AppColors.surfaceContainerHigh,
          child: Icon(
            Icons.restaurant_menu,
            size: 15,
            color: added ? AppColors.onPrimaryContainer : AppColors.textSecondary,
          ),
        ),
        title: Text(
          foodNameLocalized(food.name, food.nameFr),
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: added ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        subtitle: Text(
          '100 g · '
          '${formatNumber(food.calories)} kcal · '
          '${l10n.macroProteinLetter} ${formatNumber(food.protein)} '
          '${l10n.macroFatLetter} ${formatNumber(food.fat)} '
          '${l10n.macroCarbsLetter} ${formatNumber(food.carbs)}',
          style: textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        trailing: Icon(
          added ? Icons.check_circle : Icons.add_circle_outline,
          color: added ? AppColors.success : AppColors.primary,
        ),
        onTap: null,
      ),
    );
  }

  /// Affiche le menu « Modifier / Supprimer » après une longue pression sur
  /// un aliment de la liste des aliments sauvegardés.
  Future<void> _showFoodOptions(Food food) async {
    final l10n = context.l10n;
    final choice = await showDialog<String?>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(foodNameLocalized(food.name, food.nameFr)),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop('edit'),
            child: Row(
              children: [
                const Icon(Icons.edit_outlined),
                const SizedBox(width: 8),
                Text(l10n.edit),
              ],
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop('delete'),
            child: Row(
              children: [
                Icon(Icons.delete_outline, color: AppColors.error),
                const SizedBox(width: 8),
                Text(l10n.delete, style: TextStyle(color: AppColors.error)),
              ],
            ),
          ),
        ],
      ),
    );
    if (choice == 'edit') {
      _editFood(food);
    } else if (choice == 'delete') {
      _deleteFood(food);
    }
  }

  /// Ouvre la fiche de l'aliment pré-remplie pour modification.
  Future<void> _editFood(Food food) async {
    final l10n = context.l10n;
    final updated = await showNewFoodSheet(
      context,
      database: widget.database,
      food: food,
    );
    if (updated == null || !mounted) return;
    _refreshFoods();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.foodModified)),
    );
  }

  /// Supprime un aliment après confirmation, pour éviter les suppressions
  /// accidentelles.
  Future<void> _deleteFood(Food food) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteFoodQuestion),
        content: Text(foodNameLocalized(food.name, food.nameFr)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await widget.database.deleteFood(food.id);
    _refreshFoods();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.foodDeleted)),
    );
  }

  Widget _itemRow(_SelectedItem entry) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  foodNameLocalized(entry.food.name, entry.food.nameFr),
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${(entry.quantity * 100).round()} g · '
                  '${formatNumber(entry.food.calories * entry.quantity)} kcal',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => _changeQuantity(entry.food.id, -0.5),
                icon: const Icon(Icons.remove_circle_outline),
                iconSize: 22,
                color: AppColors.textSecondary,
                tooltip: l10n.reduce50g,
              ),
              SizedBox(
                width: 64,
                child: TextField(
                  controller: entry.controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    suffixText: 'g',
                    suffixStyle: TextStyle(fontSize: 11),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                  ),
                  onChanged: (text) => _changeGrams(entry.food.id, text),
                ),
              ),
              IconButton(
                onPressed: () => _changeQuantity(entry.food.id, 0.5),
                icon: const Icon(Icons.add_circle_outline),
                iconSize: 22,
                color: AppColors.primary,
                tooltip: l10n.increase50g,
              ),
              IconButton(
                onPressed: () => _removeItem(entry.food.id),
                icon: const Icon(Icons.delete_outline),
                iconSize: 20,
                color: AppColors.error,
                tooltip: l10n.remove,
              ),
            ],
          ),
        ],
      ),
    );
  }
}