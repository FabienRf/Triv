import 'package:flutter/material.dart';

import '../../core/l10n/food_names_fr.dart';
import '../../core/models/period.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../data/database/app_database.dart';
import '../../l10n/l10n.dart';
import 'add_meal_sheet.dart';
import 'daily_goals_sheet.dart';
import 'diet_utils.dart';
import 'diet_widgets.dart';

/// Bloc Alimentation : suivi journalier des repas et des macronutriments.
///
/// Bandeau de semaine (lun -> dim) avec les kcal par jour, résumé du jour
/// sélectionné (objectifs + barres de progression), liste des repas et
/// bouton « ＋ » pour ajouter / modifier un repas.
class DietBlockPage extends StatefulWidget {
  const DietBlockPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<DietBlockPage> createState() => _DietBlockPageState();
}

class _DietBlockPageState extends State<DietBlockPage> {
  DateTime _selected = dateOnly(DateTime.now());
  DateTime _weekMonday = DateUtils.dateOnly(DateTime.now());
  bool _loaded = false;

  DailyGoal? _goals;
  Map<DateTime, List<MealWithItems>> _mealsByDay = const {};
  Map<DateTime, double> _kcalByDay = const {};

  @override
  void initState() {
    super.initState();
    _selected = dateOnly(DateTime.now());
    _weekMonday = _mondayOf(_selected);
    _init();
  }

  Future<void> _init() async {
    await widget.database.ensureFoodSeed();
    await _load();
  }

  Future<void> _load() async {
    final today = dateOnly(DateTime.now());
    final goals = await widget.database.dailyGoalsRow();

    final weekStart = _mondayOf(_weekMonday);
    final weekEnd = weekStart.add(const Duration(days: 6));

    final days = [for (var i = 0; i < 7; i++) weekStart.add(Duration(days: i))];
    final kcal = await widget.database.kcalByDayBetween(weekStart, weekEnd);
    final mealsByDay = <DateTime, List<MealWithItems>>{};
    for (final day in days) {
      mealsByDay[day] = await widget.database.mealsDetailedForDay(day);
    }

    if (!mounted) return;
    setState(() {
      _goals = goals;
      _kcalByDay = kcal;
      _mealsByDay = mealsByDay;
      _loaded = true;
      if (!days.contains(_selected) && (weekStart.isAfter(today) || weekEnd.isBefore(today))) {
        _selected = weekStart;
      }
    });
  }

  DateTime _mondayOf(DateTime day) {
    final d = dateOnly(day);
    final delta = DateTime.monday - d.weekday;
    return d.add(Duration(days: delta));
  }

  List<DateTime> get _weekDays {
    final start = _mondayOf(_weekMonday);
    return [for (var i = 0; i < 7; i++) start.add(Duration(days: i))];
  }

  bool _isCurrentWeek() {
    final today = dateOnly(DateTime.now());
    final m = _mondayOf(today);
    return m == _mondayOf(_weekMonday);
  }

  void _shiftWeek(int delta) {
    setState(() {
      _weekMonday = _mondayOf(_weekMonday).add(Duration(days: 7 * delta));
      final days = _weekDays;
      if (!days.contains(_selected)) {
        _selected = delta < 0 ? days.last : days.first;
      }
    });
    _load();
  }

  void _goToToday() {
    setState(() {
      _weekMonday = _mondayOf(dateOnly(DateTime.now()));
      _selected = dateOnly(DateTime.now());
    });
    _load();
  }

  void _openAddMeal() {
    showAddMealPage(
      context,
      database: widget.database,
      day: _selected,
      onChanged: _load,
    );
  }

  void _openEditMeal(MealWithItems meal) {
    showAddMealPage(
      context,
      database: widget.database,
      day: _selected,
      meal: meal,
      onChanged: _load,
    );
  }

  void _openGoals() {
    showDailyGoalsSheet(
      context,
      database: widget.database,
      onChanged: _load,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.dietTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dietTitle),
        actions: [
          IconButton(
            onPressed: _openGoals,
            icon: const Icon(Icons.track_changes_outlined),
            tooltip: l10n.dailyGoals,
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + 24,
        ),
        child: FloatingActionButton(
          heroTag: 'diet-fab',
          onPressed: _openAddMeal,
          tooltip: l10n.addMeal,
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          child: const Icon(Icons.add),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _WeekStrip(
              weekDays: _weekDays,
              selected: _selected,
              kcalByDay: _kcalByDay,
              isCurrentWeek: _isCurrentWeek(),
              onSelect: (day) => setState(() => _selected = day),
              onPrevious: () => _shiftWeek(-1),
              onNext: () => _shiftWeek(1),
              onToday: _goToToday,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
                children: [
                  if (!_isCurrentWeek())
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: OutlinedButton.icon(
                          onPressed: _goToToday,
                          icon: const Icon(Icons.today, size: 18),
                          label: Text(l10n.backToToday),
                        ),
                      ),
                    ),
                  _summaryCard(),
                  const SizedBox(height: 16),
                  _section(l10n.mealsOfDay),
                  const SizedBox(height: 8),
                  ..._mealsList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Résumé du jour sélectionné
  // ---------------------------------------------------------------------

  Widget _summaryCard() {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final totals = _totalsFor(_selected);
    final goal = _goals;
    final today = dateOnly(DateTime.now());
    final isToday = _selected == today;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isToday)
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.todayBadge,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          if (isToday) const SizedBox(height: 10),
          if (goal == null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.noDailyGoal,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _openGoals,
                  icon: const Icon(Icons.track_changes_outlined, size: 18),
                  label: Text(l10n.configureGoals),
                ),
              ],
            )
          else
            MacroMiniBars(
              kcal: totals.kcal,
              protein: totals.protein,
              fat: totals.fat,
              carbs: totals.carbs,
              goalKcal: goal.calories,
              goalProtein: goal.protein,
              goalFat: goal.fat,
              goalCarbs: goal.carbs,
            ),
        ],
      ),
    );
  }

  ({double kcal, double protein, double fat, double carbs}) _totalsFor(
      DateTime day) {
    final meals = _mealsByDay[day] ?? const <MealWithItems>[];
    var kcal = 0.0;
    var protein = 0.0;
    var fat = 0.0;
    var carbs = 0.0;
    for (final m in meals) {
      kcal += m.kcal;
      protein += m.protein;
      fat += m.fat;
      carbs += m.carbs;
    }
    return (kcal: kcal, protein: protein, fat: fat, carbs: carbs);
  }

  // ---------------------------------------------------------------------
  // Repas
  // ---------------------------------------------------------------------

  List<Widget> _mealsList() {
    final l10n = context.l10n;
    final meals = [...?_mealsByDay[_selected]]
      ..sort((a, b) => a.meal.time.compareTo(b.meal.time));
    if (meals.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            children: [
              Icon(
                Icons.restaurant_menu,
                size: 32,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.noMealForDay,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      ];
    }
    return [
      for (var i = 0; i < meals.length; i++) ...[
        _MealCard(meal: meals[i], onTap: () => _openEditMeal(meals[i])),
        if (i < meals.length - 1) const SizedBox(height: 8),
      ],
    ];
  }

  Widget _section(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

/// Bandeau de sélection de la semaine (lun -> dim) avec kcal par jour.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.weekDays,
    required this.selected,
    required this.kcalByDay,
    required this.isCurrentWeek,
    required this.onSelect,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  final List<DateTime> weekDays;
  final DateTime selected;
  final Map<DateTime, double> kcalByDay;
  final bool isCurrentWeek;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final today = dateOnly(DateTime.now());

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                IconButton(
                  onPressed: onPrevious,
                  icon: const Icon(Icons.chevron_left),
                  color: AppColors.textSecondary,
                  tooltip: l10n.previousWeek,
                ),
                Expanded(
                  child: InkWell(
                    onTap: onToday,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          Text(
                            isCurrentWeek
                                ? l10n.thisWeek
                                : l10n.weekOf(formatDate(weekDays.first)),
                            style: textTheme.labelLarge?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.backToTodayLabel,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onNext,
                  icon: const Icon(Icons.chevron_right),
                  color: AppColors.textSecondary,
                  tooltip: l10n.nextWeek,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final day in weekDays) ...[
                Expanded(
                  child: InkWell(
                    onTap: () => onSelect(day),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: day == selected
                            ? AppColors.primaryContainer
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: day == today
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 1.4,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            weekdayNarrow[day.weekday - 1],
                            style: textTheme.labelSmall?.copyWith(
                              color: day == selected
                                  ? AppColors.onPrimaryContainer
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${day.day}',
                            style: textTheme.titleSmall?.copyWith(
                              color: day == selected
                                  ? AppColors.onPrimaryContainer
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            compactNum(kcalByDay[day] ?? 0),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: day == selected
                                  ? AppColors.onPrimaryContainer
                                  : AppColors.textSecondary,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Carte d'un repas : en-tête (type + heure + kcal) et aliments.
class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal, required this.onTap});

  final MealWithItems meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final type = MealType.fromDb(meal.meal.type);
    final color = mealTypeColor(type);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(mealTypeIcon(type), size: 18, color: color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      mealTypeLabel(type, l10n),
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (meal.meal.time.isNotEmpty) ...[
                    Text(
                      formatMealTime(meal.meal.time),
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Icon(
                    Icons.keyboard_arrow_right,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              MacroTotalsRow(
                kcal: meal.kcal,
                protein: meal.protein,
                fat: meal.fat,
                carbs: meal.carbs,
                compact: true,
              ),
              if (meal.items.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Divider(height: 1),
                const SizedBox(height: 4),
                for (final item in meal.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Icon(
                          Icons.circle,
                          size: 5,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            foodNameLocalized(item.food.name, item.food.nameFr),
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          '${gramsText(item.item.quantity)} g · '
                          '${formatNumber(item.kcal)} kcal',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}