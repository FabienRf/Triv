import 'package:flutter/material.dart';

import '../blocks/diet/add_meal_sheet.dart';
import '../blocks/diet/diet_block_page.dart';
import '../blocks/sleep/sleep_block_page.dart';
import '../blocks/sleep/sleep_stats.dart';
import '../blocks/weight/weight_block_page.dart';
import '../blocks/weight/weight_form.dart';
import '../blocks/weight/weight_stats.dart';
import '../blocks/block_page.dart';
import '../core/models/period.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formats.dart';
import '../data/database/app_database.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import 'settings_page.dart';

/// Indices des onglets de la barre de navigation.
class HomeTabs {
  static const int menu = 0;
  static const int sleep = 1;
  static const int weight = 2;
  static const int diet = 3;
}

/// Page d'accueil : barre de navigation basse avec 4 onglets
/// (Menu, Sommeil, Poids, Nutrition) en IndexedStack afin de
/// conserver l'état de chaque bloc.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<_MenuViewState> _menuKey = GlobalKey();
  int _index = HomeTabs.menu;

  void _selectTab(int index) {
    setState(() => _index = index);
    if (index == HomeTabs.menu) _menuKey.currentState?._reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          _MenuView(
            key: _menuKey,
            database: widget.database,
            onOpenBlock: _selectTab,
          ),
          SleepBlockPage(database: widget.database),
          WeightBlockPage(database: widget.database),
          DietBlockPage(database: widget.database),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.menu,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bedtime_outlined),
            selectedIcon: const Icon(Icons.bedtime),
            label: l10n.sleep,
          ),
          NavigationDestination(
            icon: const Icon(Icons.monitor_weight_outlined),
            selectedIcon: const Icon(Icons.monitor_weight),
            label: l10n.weight,
          ),
          NavigationDestination(
            icon: const Icon(Icons.restaurant_outlined),
            selectedIcon: const Icon(Icons.restaurant),
            label: l10n.nutrition,
          ),
        ],
      ),
    );
  }
}

/// Onglet Menu : tableau de bord « Aujourd'hui » en tuiles bento (Poids et
/// Nutrition côte à côte, Sommeil en pleine largeur) avec accès aux blocs et
/// ajout rapide depuis chaque tuile.
class _MenuView extends StatefulWidget {
  const _MenuView({
    super.key,
    required this.database,
    required this.onOpenBlock,
  });

  final AppDatabase database;
  final ValueChanged<int> onOpenBlock;

  @override
  State<_MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<_MenuView> {
  String _name = "";
  DateTime _today = dateOnly(DateTime.now());
  SleepEntry? _sleep;
  List<SleepEntry> _recentSleep = const [];
  List<WeightEntry> _recentWeight = const [];
  WeightGoalData? _goal;
  double _mealKcal = 0;
  int _mealCount = 0;
  double _dietGoalKcal = 2000;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final today = dateOnly(DateTime.now());
    final lastNight = lastCompleteNight(today);
    final name = await widget.database.getAccountName();
    final recentSleep = await widget.database.sleepEntriesBetween(
      lastNight.subtract(const Duration(days: 6)),
      lastNight,
    );
    final recentWeight = await widget.database.recentWeightEntries();
    final goal = await widget.database.weightGoalRow();
    final meals = await widget.database.mealsDetailedForDay(today);
    final dietGoals = await widget.database.dailyGoalsRow();

    var mealKcal = 0.0;
    for (final m in meals) {
      mealKcal += m.kcal;
    }

    SleepEntry? lastEntry;
    for (final e in recentSleep) {
      if (dateOnly(e.day) == lastNight) lastEntry = e;
    }

    if (!mounted) return;
    setState(() {
      _today = today;
      _name = name ?? "";
      _sleep = lastEntry;
      _recentSleep = recentSleep;
      _recentWeight = recentWeight;
      _goal = goal;
      _mealKcal = mealKcal;
      _mealCount = meals.length;
      _dietGoalKcal = dietGoals?.calories ?? 2000;
      _loaded = true;
    });
  }

  void _openSettings() {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => SettingsPage(database: widget.database),
          ),
        )
        .then((_) {
      if (!mounted) return;
      _reload();
    });
  }

  Future<void> _addSleep() async {
    await showBlockFormSheet(
      context,
      title: context.l10n.newNight,
      form: SleepForm(
        database: widget.database,
        day: lastCompleteNight(_today),
        onSaved: _reload,
      ),
    );
  }

  Future<void> _addWeight() async {
    await showBlockFormSheet(
      context,
      title: context.l10n.newEntryFor(context.l10n.weight),
      form: WeightForm(
        database: widget.database,
        day: _today,
        onSaved: _reload,
      ),
    );
  }

  Future<void> _addMeal() async {
    await showAddMealPage(
      context,
      database: widget.database,
      day: _today,
      onChanged: _reload,
    );
  }

  // ---------------------------------------------------------------------
  // Tuiles
  // ---------------------------------------------------------------------

  Widget _surface({required Widget child, VoidCallback? onTap, Key? key}) {
    return Container(
      key: key,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: onTap == null ? child : InkWell(onTap: onTap, child: child),
      ),
    );
  }

  Widget _tileHeader({
    required IconData icon,
    required String title,
    required String addTooltip,
    VoidCallback? onAdd,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: AppColors.primary, size: 16),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          onPressed: onAdd,
          icon: const Icon(Icons.add_circle_outline, size: 22),
          color: AppColors.textSecondary,
          tooltip: addTooltip,
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _gauge(double value) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 8,
        backgroundColor: AppColors.surfaceContainerHighest,
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
      ),
    );
  }

  Widget _value(String text, {Color? color}) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: color ?? AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
    );
  }

  Widget _hint(String text, {Color? color}) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: color ?? AppColors.textSecondary,
          ),
    );
  }

  Widget _greeting(AppLocalizations l10n) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.helloGreeting,
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _name.isEmpty ? "..." : _name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              formatDateLong(_today),
              maxLines: 1,
              textAlign: TextAlign.end,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _weightTile(AppLocalizations l10n) {
    final weight = _recentWeight.isEmpty ? null : _recentWeight.first;
    final goal = _goal;
    final progress = weight != null && goal != null
        ? weightGoalProgress(goal, weight.weightKg)
        : null;

    return _surface(
      key: const Key('menuTileWeight'),
      onTap: () => widget.onOpenBlock(HomeTabs.weight),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tileHeader(
              icon: Icons.monitor_weight_outlined,
              title: l10n.weight,
              addTooltip: l10n.newEntry,
              onAdd: _addWeight,
            ),
            const SizedBox(height: 10),
            _value(
              weight == null ? l10n.noWeighIn : '${formatNumber(weight.weightKg)} kg',
            ),
            const SizedBox(height: 10),
            if (progress != null) ...[
              _gauge(progress.progress),
              const SizedBox(height: 8),
              _hint(
                progress.rest > 0
                    ? l10n.goalRemaining(formatNumber(progress.rest))
                    : l10n.goalReached,
              ),
            ] else
              _hint(goal == null ? l10n.addGoal : ''),
            if (weight != null && _recentWeight.length > 1) ...[
              const SizedBox(height: 4),
              _hint(
                '${formatSigned(weight.weightKg - _recentWeight[1].weightKg)} kg'
                ' · ${formatDayMonth(_recentWeight[1].day)}',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _nutritionTile(AppLocalizations l10n) {
    final hasMeals = _mealCount > 0;
    final remaining = _dietGoalKcal - _mealKcal;
    return _surface(
      key: const Key('menuTileNutrition'),
      onTap: () => widget.onOpenBlock(HomeTabs.diet),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tileHeader(
              icon: Icons.restaurant_outlined,
              title: l10n.nutrition,
              addTooltip: l10n.newEntry,
              onAdd: _addMeal,
            ),
            const SizedBox(height: 10),
            if (hasMeals) ...[
              _value('${_mealKcal.round()} kcal'),
              const SizedBox(height: 10),
              _gauge(
                _dietGoalKcal <= 0
                    ? 0
                    : (_mealKcal / _dietGoalKcal).clamp(0.0, 1.0),
              ),
              const SizedBox(height: 8),
              _hint(
                remaining >= 0
                    ? l10n.kcalRemaining(remaining.round())
                    : l10n.kcalFraction(
                        _mealKcal.round(),
                        _dietGoalKcal.round(),
                      ),
                color: remaining < 0 ? AppColors.error : null,
              ),
              const SizedBox(height: 4),
              _hint(l10n.mealsCount(_mealCount)),
            ] else
              _hint(l10n.noMealEntered),
          ],
        ),
      ),
    );
  }

  Widget _sleepTile(AppLocalizations l10n) {
    final e = _sleep;
    final avg = sleepAverages7d(
      _recentSleep,
      through: lastCompleteNight(_today),
    );
    return _surface(
      key: const Key('menuTileSleep'),
      onTap: () => widget.onOpenBlock(HomeTabs.sleep),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tileHeader(
              icon: Icons.bedtime_outlined,
              title: l10n.sleep,
              addTooltip: l10n.newNight,
              onAdd: _addSleep,
            ),
            const SizedBox(height: 10),
            if (e == null)
              _hint(l10n.notRecorded)
            else
              _value(
                '${formatDuration(sleepDurationMinutes(e))}'
                ' · ${l10n.felt(e.feeling)}',
              ),
            if (avg != null) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _miniMetric(
                      l10n.avgNights7d,
                      formatDuration(avg.durationMinutes),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _miniMetric(
                      l10n.avgBedtime7d,
                      formatTime(avg.bedtime),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _miniMetric(String label, String value) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          style: textTheme.titleSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Triv'),
        actions: [
          IconButton(
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settings,
          ),
        ],
      ),
      body: SafeArea(
        child: !_loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  _greeting(l10n),
                  const SizedBox(height: 16),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _weightTile(l10n)),
                        const SizedBox(width: 12),
                        Expanded(child: _nutritionTile(l10n)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _sleepTile(l10n),
                ],
              ),
      ),
    );
  }
}