import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'calorie_weight_correlation.dart';

/// Carte affichant la corrélation descriptive Calories ↔ Poids sur 14 jours.
class CalorieWeightCard extends StatelessWidget {
  const CalorieWeightCard({super.key, required this.insight});

  final CalorieWeightInsight insight;

  String _message(AppLocalizations l10n) {
    final deltaKcal = insight.avgCalorieDelta.round();
    return switch (insight.trend) {
      CalorieWeightTrend.deficitLoss => l10n.correlationDeficitLoss(deltaKcal),
      CalorieWeightTrend.surplusGain => l10n.correlationSurplusGain(deltaKcal),
      CalorieWeightTrend.deficitGain => l10n.correlationDeficitGain(deltaKcal),
      CalorieWeightTrend.surplusLoss => l10n.correlationSurplusLoss(deltaKcal),
      CalorieWeightTrend.stable => l10n.correlationStable,
      CalorieWeightTrend.insufficientData => l10n.correlationInsufficient,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      key: const Key('calorieWeightCorrelationCard'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.insights_outlined,
                color: AppColors.textSecondary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.correlationTitle,
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (insight.hasEnoughData) ...[
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                Text(
                  l10n.correlationAvgKcal(insight.avgKcal.round()),
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  l10n.correlationWeightDelta(
                    formatSigned(insight.weightDeltaKg),
                  ),
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Text(
            _message(l10n),
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
