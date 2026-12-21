import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../l10n/l10n.dart';
import 'diet_utils.dart';

/// Ligne compacte des totaux d'un repas : kcal + P / L / G.
class MacroTotalsRow extends StatelessWidget {
  const MacroTotalsRow({
    super.key,
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
    this.compact = false,
  });

  final double kcal;
  final double protein;
  final double fat;
  final double carbs;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
        );
    Widget chip(String label, double value, IconData icon) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.textSecondary),
          const SizedBox(width: 3),
          Text(
            '$label ${formatNumber(value)}',
            style: style?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_fire_department,
              size: 13,
              color: AppColors.sleepOrangeIcon,
            ),
            const SizedBox(width: 3),
            Text(
              '${compact ? kcal.round() : formatNumber(kcal)} kcal',
              style: style?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        chip(l10n.macroProteinLetter, protein, Icons.fitness_center),
        chip(l10n.macroFatLetter, fat, Icons.water_drop_outlined),
        chip(l10n.macroCarbsLetter, carbs, Icons.grain),
      ],
    );
  }
}

/// Quatre barres de progression (kcal, P, L, G) sur une seule ligne,
/// au format de la barre de poids : indication à l'intérieur de la barre,
/// côté gauche, et « x / y » en dessous.
class MacroMiniBars extends StatelessWidget {
  const MacroMiniBars({
    super.key,
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
    required this.goalKcal,
    required this.goalProtein,
    required this.goalFat,
    required this.goalCarbs,
  });

  final double kcal;
  final double protein;
  final double fat;
  final double carbs;
  final double goalKcal;
  final double goalProtein;
  final double goalFat;
  final double goalCarbs;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _MiniBar(
            icon: Icons.local_fire_department,
            value: kcal,
            goal: goalKcal,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _MiniBar(
            letter: l10n.macroProteinLetter,
            value: protein,
            goal: goalProtein,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _MiniBar(
            letter: l10n.macroFatLetter,
            value: fat,
            goal: goalFat,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _MiniBar(
            letter: l10n.macroCarbsLetter,
            value: carbs,
            goal: goalCarbs,
          ),
        ),
      ],
    );
  }
}

/// Barre compacte : le symbole (icône / lettre) est placé dans la barre,
/// à gauche, sans fond ; « x / y » en dessous. Les quatre barres partagent
/// la même couleur de progression, quel que soit le dépassement d'objectif ;
/// seule la valeur en dessous bascule alors en couleur d'erreur.
class _MiniBar extends StatelessWidget {
  const _MiniBar({
    this.icon,
    this.letter,
    required this.value,
    required this.goal,
  });

  final IconData? icon;
  final String? letter;
  final double value;
  final double goal;

  String _fmt(double v) => v >= 100 ? compactNum(v) : formatNumber(v);

  String get _text => '${_fmt(value)} / ${_fmt(goal)}';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final over = goal > 0 && value > goal;
    final fraction = goal <= 0 ? 0.0 : (value / goal).clamp(0.0, 1.0);

    // Remplissage : une seule couleur, jamais modifiée par un dépassement.
    // Sur fond sombre vide, un libellé noir deviendrait illisible ; on garde
    // un bon contraste tant que la jauge n'a pas couvert le libellé.
    final barColor = AppColors.primary;
    final labelColor = (AppColors.isDark && fraction < 0.18)
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 16,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(color: AppColors.surfaceContainerHighest),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: fraction,
                    heightFactor: 1.0,
                    child: ColoredBox(color: barColor),
                  ),
                ),
                Positioned(
                  left: 6,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: icon != null
                        ? Icon(icon, size: 12, color: labelColor)
                        : Text(
                            letter!,
                            style: textTheme.labelSmall?.copyWith(
                              color: labelColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                              height: 1,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: textTheme.labelSmall?.copyWith(
            color: over ? AppColors.error : AppColors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}