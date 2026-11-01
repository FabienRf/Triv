import 'package:flutter/widgets.dart';

import 'app_localizations.dart';
import 'app_localizations_fr.dart';

/// Accès aux traductions depuis n'importe quel contexte.
///
/// Retourne l'instance fournie par [MaterialApp]. Si aucun délégué n'est
/// présent (widgets isolés, tests), bascule sur le français pour préserver
/// le comportement historique de l'application.
extension L10nX on BuildContext {
  AppLocalizations get l10n {
    final localizations =
        Localizations.of<AppLocalizations>(this, AppLocalizations);
    return localizations ?? _frenchFallback;
  }
}

/// Instance française « froide », utilisée uniquement en l'absence de
/// délégués de localisation (fallback).
final AppLocalizations _frenchFallback = AppLocalizationsFr();