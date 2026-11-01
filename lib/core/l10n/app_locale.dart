import 'package:flutter/widgets.dart';

/// Codes de langue pris en charge par l'application.
abstract final class AppLanguages {
  static const String french = 'fr';
  static const String english = 'en';

  static const List<Locale> supported = [
    Locale(french),
    Locale(english),
  ];

  static const Locale fallback = Locale(french);

  static bool isSupported(String? code) =>
      code == french || code == english;
}

/// Locale courant de l'application (mode réactif, comme [themeDarkMode]).
///
/// Les formateurs et le sélecteur de langue le lisent ; [MaterialApp] est
/// reconstruit à chaque changement via un ValueListenableBuilder.
final ValueNotifier<Locale> currentLocale =
    ValueNotifier<Locale>(AppLanguages.fallback);

/// Vrai lorsque la locale active est le français.
bool get isLocaleFrench => currentLocale.value.languageCode == AppLanguages.french;