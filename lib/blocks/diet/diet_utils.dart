import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../l10n/app_localizations.dart';

/// Types de repas reconnus (valeurs stockées en base).
enum MealType {
  breakfast,
  lunch,
  dinner,
  snack;

  /// Valeur stockée en base.
  String get dbValue => name;

  static MealType fromDb(String value) {
    return MealType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => MealType.snack,
    );
  }
}

/// Libellé localisé d'un type de repas.
String mealTypeLabel(MealType type, AppLocalizations l10n) => switch (type) {
      MealType.breakfast => l10n.mealTypeBreakfast,
      MealType.lunch => l10n.mealTypeLunch,
      MealType.dinner => l10n.mealTypeDinner,
      MealType.snack => l10n.mealTypeSnack,
    };

/// Icône d'un type de repas.
IconData mealTypeIcon(MealType type) => switch (type) {
      MealType.breakfast => Icons.free_breakfast_outlined,
      MealType.lunch => Icons.lunch_dining_outlined,
      MealType.dinner => Icons.dinner_dining_outlined,
      MealType.snack => Icons.cookie_outlined,
    };

/// Couleur d'accent d'un type de repas (liste déroulante).
Color mealTypeColor(MealType type) => switch (type) {
      MealType.breakfast => AppColors.sleepOrangeIcon,
      MealType.lunch => AppColors.primary,
      MealType.dinner => AppColors.tertiary,
      MealType.snack => AppColors.secondary,
    };

/// `H:mm` à partir d'un libellé « HH:mm » (chaîne persistée en base).
String formatMealTime(String time) {
  final parts = time.split(':');
  if (parts.length != 2) return time;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return time;
  return formatTime(h * 60 + m);
}

/// Nombre compact pour les étiquettes de la semaine : `1 240` kcal.
String compactNum(double value) {
  final rounded = value.round();
  final text = rounded.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    if (i > 0 && (text.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(text[i]);
  }
  return buffer.toString();
}