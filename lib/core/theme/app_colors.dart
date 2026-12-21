import 'package:flutter/material.dart';

/// Notifieur global du mode sombre/clair. Les widgets et le thème le
/// consultent via [AppColors.isDark] ; la racine de l'application
/// reconstruit [MaterialApp] avec ce ValueNotifier.
final ValueNotifier<bool> themeDarkMode = ValueNotifier<bool>(false);

/// Notifieur global de la couleur principale choisie dans les paramètres.
///
/// `null` = palette d'origine de l'application. Les tons dérivés (conteneur,
/// texte sur couleur, variante sombre) sont calculés à partir de cette
/// couleur, afin que le nouveau thème reste cohérent et que les transparences
/// dérivées de la teinte (`AppColors.primary.withValues(alpha: …)`) suivent
/// elles aussi le choix de l'utilisateur.
final ValueNotifier<Color?> themePrimaryColor = ValueNotifier<Color?>(null);

/// Sérialisation d'une couleur pour la base de données (`#RRGGBB`).
String colorToHex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// Relit une couleur stockée (`#RRGGBB` ou `#AARRGGBB`).
/// Renvoie `null` si la chaîne est vide ou illisible.
Color? colorFromHex(String hex) {
  final value = hex.trim().replaceFirst('#', '');
  if (value.length != 6 && value.length != 8) return null;
  final parsed = int.tryParse(value, radix: 16);
  if (parsed == null) return null;
  return Color(value.length == 6 ? 0xFF000000 | parsed : parsed);
}

/// Les huit tons de la couleur primaire, pour un thème clair et un thème
/// sombre.
class PrimaryPalette {
  const PrimaryPalette({
    required this.lightPrimary,
    required this.lightOnPrimary,
    required this.lightPrimaryContainer,
    required this.lightOnPrimaryContainer,
    required this.darkPrimary,
    required this.darkOnPrimary,
    required this.darkPrimaryContainer,
    required this.darkOnPrimaryContainer,
  });

  /// Palette d'origine de l'application (bleu/vert).
  static const PrimaryPalette defaultPalette = PrimaryPalette(
    lightPrimary: Color(0xFF006A60),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightPrimaryContainer: Color(0xFF9CF2E4),
    lightOnPrimaryContainer: Color(0xFF00201C),
    darkPrimary: Color(0xFF79D7C7),
    darkOnPrimary: Color(0xFF003731),
    darkPrimaryContainer: Color(0xFF005048),
    darkOnPrimaryContainer: Color(0xFF9CF2E4),
  );

  final Color lightPrimary;
  final Color lightOnPrimary;
  final Color lightPrimaryContainer;
  final Color lightOnPrimaryContainer;
  final Color darkPrimary;
  final Color darkOnPrimary;
  final Color darkPrimaryContainer;
  final Color darkOnPrimaryContainer;

  /// Dérive tous les tons d'une couleur choisie par l'utilisateur.
  ///
  /// La teinte et la saturation choisies sont conservées ; seule la
  /// luminosité est ajustée pour garantir la lisibilité : le ton du thème
  /// sombre est éclairci (il se pose sur un fond sombre), le ton conteneur est
  /// très clair en thème clair et très sombre en thème sombre, et les textes
  /// posés sur la couleur prennent le blanc ou un noir selon sa luminosité.
  factory PrimaryPalette.fromBase(Color base) {
    final hsl = HSLColor.fromColor(base);
    final light = hsl.withLightness(hsl.lightness.clamp(0.0, 0.62));
    final dark = HSLColor.fromColor(hsl.withLightness(0.74).toColor())
        .withSaturation((hsl.saturation * 0.8).clamp(0.0, 1.0));
    final containerLight =
        HSLColor.fromColor(hsl.withLightness(0.90).toColor())
            .withSaturation((hsl.saturation * 0.7).clamp(0.0, 1.0));
    final containerDark =
        HSLColor.fromColor(hsl.withLightness(0.26).toColor())
            .withSaturation((hsl.saturation * 0.7).clamp(0.0, 1.0));
    final onLightBase =
        hsl.lightness > 0.5 ? const Color(0xFF16201E) : const Color(0xFFFFFFFF);
    return PrimaryPalette(
      lightPrimary: light.toColor(),
      lightOnPrimary: onLightBase,
      lightPrimaryContainer: containerLight.toColor(),
      lightOnPrimaryContainer:
          HSLColor.fromColor(hsl.withLightness(0.22).toColor()).toColor(),
      darkPrimary: dark.toColor(),
      darkOnPrimary:
          HSLColor.fromColor(hsl.withLightness(0.16).toColor()).toColor(),
      darkPrimaryContainer: containerDark.toColor(),
      darkOnPrimaryContainer:
          HSLColor.fromColor(hsl.withLightness(0.86).toColor()).toColor(),
    );
  }
}

/// Palette unique de l'application (cahier des charges, section 5.4).
///
/// Chaque couleur existe en variante claire (`lightXxx`) et sombre
/// (`darkXxx`). Les accès sans préfixe (ex. [AppColors.primary])
/// renvoient la variante active selon le thème. Aucune couleur hors de
/// cette palette ne doit être utilisée dans l'interface, y compris dans
/// les graphiques. Les tons alpha (transparences) appliqués à ces
/// couleurs restent autorisés car ils sont dérivés de la même teinte.
abstract final class AppColors {
  static bool get isDark => themeDarkMode.value;

  // ---- Couleurs primaires ---------------------------------------------
  /// Palette primaire active : celle choisie par l'utilisateur, ou celle
  /// d'origine si aucune couleur n'a été définie.
  static PrimaryPalette get _palette {
    final custom = themePrimaryColor.value;
    return custom == null
        ? PrimaryPalette.defaultPalette
        : PrimaryPalette.fromBase(custom);
  }

  static Color get lightPrimary => _palette.lightPrimary;
  static Color get lightOnPrimary => _palette.lightOnPrimary;
  static Color get lightPrimaryContainer => _palette.lightPrimaryContainer;
  static Color get lightOnPrimaryContainer => _palette.lightOnPrimaryContainer;

  static Color get darkPrimary => _palette.darkPrimary;
  static Color get darkOnPrimary => _palette.darkOnPrimary;
  static Color get darkPrimaryContainer => _palette.darkPrimaryContainer;
  static Color get darkOnPrimaryContainer => _palette.darkOnPrimaryContainer;

  static Color get primary => isDark ? darkPrimary : lightPrimary;
  static Color get onPrimary => isDark ? darkOnPrimary : lightOnPrimary;
  static Color get primaryContainer =>
      isDark ? darkPrimaryContainer : lightPrimaryContainer;
  static Color get onPrimaryContainer =>
      isDark ? darkOnPrimaryContainer : lightOnPrimaryContainer;

  static const Color lightSecondary = Color(0xFF4B635D);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFCDE9E1);
  static const Color lightOnSecondaryContainer = Color(0xFF07201B);

  static const Color darkSecondary = Color(0xFFB1CCC5);
  static const Color darkOnSecondary = Color(0xFF1C3530);
  static const Color darkSecondaryContainer = Color(0xFF334C46);
  static const Color darkOnSecondaryContainer = Color(0xFFCDE9E1);

  static Color get secondary => isDark ? darkSecondary : lightSecondary;
  static Color get onSecondary => isDark ? darkOnSecondary : lightOnSecondary;
  static Color get secondaryContainer =>
      isDark ? darkSecondaryContainer : lightSecondaryContainer;
  static Color get onSecondaryContainer =>
      isDark ? darkOnSecondaryContainer : lightOnSecondaryContainer;

  static const Color lightTertiary = Color(0xFF456179);
  static const Color lightOnTertiary = Color(0xFFFFFFFF);
  static const Color lightTertiaryContainer = Color(0xFFCBE5FF);
  static const Color lightOnTertiaryContainer = Color(0xFF001E30);

  static const Color darkTertiary = Color(0xFFAACBE5);
  static const Color darkOnTertiary = Color(0xFF0F3247);
  static const Color darkTertiaryContainer = Color(0xFF2C4A63);
  static const Color darkOnTertiaryContainer = Color(0xFFCBE5FF);

  static Color get tertiary => isDark ? darkTertiary : lightTertiary;
  static Color get onTertiary => isDark ? darkOnTertiary : lightOnTertiary;
  static Color get tertiaryContainer =>
      isDark ? darkTertiaryContainer : lightTertiaryContainer;
  static Color get onTertiaryContainer =>
      isDark ? darkOnTertiaryContainer : lightOnTertiaryContainer;

  // ---- Couleurs neutres / fond (unslop: rampe graphite calme) ----------
  static const Color lightBackground = Color(0xFFF6F6F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFF2F2F1);
  static const Color lightSurfaceContainer = Color(0xFFECECEB);
  static const Color lightSurfaceContainerHigh = Color(0xFFE7E7E6);
  static const Color lightSurfaceContainerHighest = Color(0xFFE2E3E2);
  static const Color lightSurfaceVariant = Color(0xFFE6E7E6);
  static const Color lightOnSurfaceVariant = Color(0xFF525453);

  static const Color darkBackground = Color(0xFF121213);
  static const Color darkSurface = Color(0xFF19191B);
  static const Color darkSurfaceContainerLowest = Color(0xFF0E0E0F);
  static const Color darkSurfaceContainerLow = Color(0xFF161618);
  static const Color darkSurfaceContainer = Color(0xFF1D1D1F);
  static const Color darkSurfaceContainerHigh = Color(0xFF232325);
  static const Color darkSurfaceContainerHighest = Color(0xFF2B2B2E);
  static const Color darkSurfaceVariant = Color(0xFF2B2B2E);
  static const Color darkOnSurfaceVariant = Color(0xFFA1A1A6);

  static Color get background => isDark ? darkBackground : lightBackground;
  static Color get surface => isDark ? darkSurface : lightSurface;
  static Color get surfaceContainerLowest =>
      isDark ? darkSurfaceContainerLowest : lightSurfaceContainerLowest;
  static Color get surfaceContainerLow =>
      isDark ? darkSurfaceContainerLow : lightSurfaceContainerLow;
  static Color get surfaceContainer =>
      isDark ? darkSurfaceContainer : lightSurfaceContainer;
  static Color get surfaceContainerHigh =>
      isDark ? darkSurfaceContainerHigh : lightSurfaceContainerHigh;
  static Color get surfaceContainerHighest =>
      isDark ? darkSurfaceContainerHighest : lightSurfaceContainerHighest;
  static Color get surfaceVariant =>
      isDark ? darkSurfaceVariant : lightSurfaceVariant;
  static Color get onSurfaceVariant =>
      isDark ? darkOnSurfaceVariant : lightOnSurfaceVariant;

  static const Color lightTextPrimary = Color(0xFF171717);
  static const Color lightTextSecondary = Color(0xFF575958);

  static const Color darkTextPrimary = Color(0xFFEDEDED);
  static const Color darkTextSecondary = Color(0xFF9E9EA4);

  static Color get textPrimary => isDark ? darkTextPrimary : lightTextPrimary;
  static Color get textSecondary =>
      isDark ? darkTextSecondary : lightTextSecondary;

  static const Color lightOutline = Color(0xFF737574);
  static const Color lightOutlineVariant = Color(0x16171717);

  static const Color darkOutline = Color(0xFF7A7A80);
  static const Color darkOutlineVariant = Color(0x18EDEDED);

  static Color get outline => isDark ? darkOutline : lightOutline;
  static Color get outlineVariant =>
      isDark ? darkOutlineVariant : lightOutlineVariant;

  static const Color lightInverseSurface = Color(0xFF2E3130);
  static const Color lightOnInverseSurface = Color(0xFFEFF1ED);

  static const Color darkInverseSurface = Color(0xFFE0E7E2);
  static const Color darkOnInverseSurface = Color(0xFF2A302D);

  static Color get inverseSurface =>
      isDark ? darkInverseSurface : lightInverseSurface;
  static Color get onInverseSurface =>
      isDark ? darkOnInverseSurface : lightOnInverseSurface;

  static const Color shadow = Color(0x14000000);
  static const Color scrim = Color(0x52000000);

  // ---- Couleurs fonctionnelles ----------------------------------------
  static const Color lightError = Color(0xFFBA1A1A);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color lightOnErrorContainer = Color(0xFF410002);

  static const Color darkError = Color(0xFFFFB4AB);
  static const Color darkOnError = Color(0xFF690005);
  static const Color darkErrorContainer = Color(0xFF93000A);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);

  static Color get error => isDark ? darkError : lightError;
  static Color get onError => isDark ? darkOnError : lightOnError;
  static Color get errorContainer =>
      isDark ? darkErrorContainer : lightErrorContainer;
  static Color get onErrorContainer =>
      isDark ? darkOnErrorContainer : lightOnErrorContainer;

  /// Code couleur du bloc sommeil (calendrier annuel).
  static const Color lightSleepRed = Color(0xFFE76F51);
  static const Color lightSleepOrange = Color(0xFFE9A23B);
  static const Color lightSleepLightGreen = Color(0xFF8FCB91);
  static const Color lightSleepDarkGreen = Color(0xFF4F9D69);
  static const Color lightSleepYellow = Color(0xFFE9D66B);

  static const Color darkSleepRed = Color(0xFFE76F51);
  static const Color darkSleepOrange = Color(0xFFE9A23B);
  static const Color darkSleepLightGreen = Color(0xFF8FCB91);
  static const Color darkSleepDarkGreen = Color(0xFF4F9D69);
  static const Color darkSleepYellow = Color(0xFFE9D66B);

  static Color get sleepRed => isDark ? darkSleepRed : lightSleepRed;
  static Color get sleepOrange => isDark ? darkSleepOrange : lightSleepOrange;
  static Color get sleepLightGreen =>
      isDark ? darkSleepLightGreen : lightSleepLightGreen;
  static Color get sleepDarkGreen =>
      isDark ? darkSleepDarkGreen : lightSleepDarkGreen;
  static Color get sleepYellow => isDark ? darkSleepYellow : lightSleepYellow;

  static Color get success => sleepLightGreen;

  /// Couleur des icônes de série (flamme) dans le curseur de série.
  static const Color lightSleepOrangeIcon = Color(0xFFE16A00);
  static const Color darkSleepOrangeIcon = Color(0xFFFFAA66);
  static Color get sleepOrangeIcon =>
      isDark ? darkSleepOrangeIcon : lightSleepOrangeIcon;

  /// Couleur du calendrier sommeil selon la durée (heures).
  static Color sleepColorFor(double hours) {
    if (hours < 6) return sleepRed;
    if (hours < 7) return sleepOrange;
    if (hours < 8) return sleepLightGreen;
    if (hours < 9) return sleepDarkGreen;
    return sleepYellow;
  }
}