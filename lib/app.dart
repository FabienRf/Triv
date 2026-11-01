import 'package:flutter/material.dart';

import 'core/l10n/app_locale.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/database/app_database.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_page.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';

/// Racine de l'application.
class SuiviApp extends StatefulWidget {
  const SuiviApp({super.key, required this.database});

  final AppDatabase database;

  @override
  State<SuiviApp> createState() => _SuiviAppState();
}

class _SuiviAppState extends State<SuiviApp> {
  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final dark = await widget.database.getDarkMode();
    themeDarkMode.value = dark;
    final language = await widget.database.getLanguage();
    if (AppLanguages.isSupported(language)) {
      currentLocale.value = Locale(language);
    }
    themePrimaryColor.value =
        colorFromHex(await widget.database.getPrimaryColor());
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: themeDarkMode,
      builder: (context, dark, _) {
        return ValueListenableBuilder<Locale>(
          valueListenable: currentLocale,
          builder: (context, locale, _) {
            return ValueListenableBuilder<Color?>(
              valueListenable: themePrimaryColor,
              builder: (context, primaryColor, child) {
                return MaterialApp(
                  title: 'Triv',
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLanguages.supported,
                  locale: locale,
                  home: EntryPoint(database: widget.database),
                );
              },
            );
          },
        );
      },
    );
  }
}

/// Séquence de démarrage : splash → onboarding (premier lancement) ou accueil.
class EntryPoint extends StatefulWidget {
  const EntryPoint({super.key, required this.database});

  final AppDatabase database;

  @override
  State<EntryPoint> createState() => _EntryPointState();
}

class _EntryPointState extends State<EntryPoint> {
  static const Duration _splashDuration = Duration(milliseconds: 1600);

  String? _name;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    String? name;
    try {
      name = await widget.database.getAccountName();
    } catch (e, s) {
      debugPrint('EntryPoint: impossible de lire le compte ($e)\n$s');
    }
    if (!mounted) return;
    setState(() => _name = name);
    await Future<void>.delayed(_splashDuration);
    if (!mounted || _navigated) return;
    _navigated = true;

    final Widget next = (name == null || name.trim().isEmpty)
        ? OnboardingPage(database: widget.database)
        : HomePage(database: widget.database);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SplashScreen(name: _name);
  }
}