import 'package:flutter/material.dart';

import '../../data/database/app_database.dart';
import '../l10n/app_locale.dart';
import '../models/block_config.dart';
import 'app_colors.dart';

/// Synchronise les préférences persistées en base (thème, langue, couleur
/// principale, ordre/visibilité des blocs) avec les notifieurs globaux.
Future<void> applyAccountPreferences(AppDatabase database) async {
  themeDarkMode.value = await database.getDarkMode();
  final language = await database.getLanguage();
  if (AppLanguages.isSupported(language)) {
    currentLocale.value = Locale(language);
  }
  themePrimaryColor.value = colorFromHex(await database.getPrimaryColor());
  blockPreferencesNotifier.value =
      BlockConfigCodec.decode(await database.getBlockConfig());
}
