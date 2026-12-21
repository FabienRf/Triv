import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../l10n/l10n.dart';

/// Statistique affichée dans la grille 2 colonnes de [BlockPage].
class BlockStat {
  const BlockStat({required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;
}

/// Feuille basse partagée par les blocs pour la saisie manuelle.
Future<void> showBlockFormSheet(
  BuildContext context, {
  required String title,
  required Widget form,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return AnimatedPadding(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom +
              MediaQuery.paddingOf(context).bottom,
        ),
        child: _BlockFormSheet(title: title, form: form),
      );
    },
  );
}

/// Composant de page générique partagé par tous les blocs (sommeil,
/// habitudes, poids, futurs blocs).
///
/// Structure fixe (cahier des charges, section 5.2) :
///  1. filtres de période optionnels,
///  2. [topWidget] optionnel (ex. poids actuel),
///  3. graphique en grand,
///  4. blocs d'information en grille 2 colonnes,
///  5. [footerWidget] optionnel (ex. barre de progression),
///  6. bouton « + » flottant ouvrant le formulaire de saisie.
class BlockPage extends StatelessWidget {
  const BlockPage({
    super.key,
    required this.title,
    required this.chart,
    required this.form,
    this.stats = const [],
    this.statsLayout,
    this.filters,
    this.topWidget,
    this.footerWidget,
    this.scrollable = true,
  });

  final String title;
  final Widget chart;
  final List<BlockStat> stats;
  final Widget? statsLayout;
  final Widget form;
  final Widget? filters;
  final Widget? topWidget;
  final Widget? footerWidget;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: bottomInset + 24),
        child: FloatingActionButton(
          heroTag: 'block-fab-$title',
          onPressed: () => showBlockFormSheet(
            context,
            title: context.l10n.newEntryFor(title),
            form: form,
          ),
          tooltip: context.l10n.newEntry,
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          child: const Icon(Icons.add),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: scrollable
              ? const AlwaysScrollableScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (filters != null) ...[
                filters!,
                const SizedBox(height: 12),
              ],
              if (topWidget != null) ...[
                topWidget!,
                const SizedBox(height: 12),
              ],
              ChartCard(child: chart),
              const SizedBox(height: 16),
              if (statsLayout != null)
                statsLayout!
              else if (stats.isEmpty)
Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        context.l10n.noDataPeriod,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ),
                  )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final tileWidth = (constraints.maxWidth - 12) / 2;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final stat in stats)
                          SizedBox(
                            width: tileWidth,
                            child: _StatCard(stat: stat),
                          ),
                      ],
                    );
                  },
                ),
              if (footerWidget != null) ...[
                const SizedBox(height: 16),
                footerWidget!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Carte de fond d'un bloc (graphique, planning, régularité…), réutilisable
/// par les pages de blocs qui affichent une section supplémentaire.
class ChartCard extends StatelessWidget {
  const ChartCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: child,
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final BlockStat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (stat.icon != null) ...[
            Icon(stat.icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stat.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stat.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockFormSheet extends StatelessWidget {
  const _BlockFormSheet({required this.title, required this.form});

  final String title;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 16),
          form,
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}