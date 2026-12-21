import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Identifiants stables des blocs de suivi disponibles dans l'application.
enum AppBlockId {
  sleep('sleep'),
  weight('weight'),
  diet('diet'),
  hydration('hydration');

  const AppBlockId(this.key);

  final String key;

  static AppBlockId? fromKey(String key) {
    for (final id in values) {
      if (id.key == key) return id;
    }
    return null;
  }
}

/// Préférence d'affichage et d'ordre pour un bloc donné.
class BlockPreference {
  const BlockPreference({required this.id, required this.visible});

  final AppBlockId id;
  final bool visible;

  BlockPreference copyWith({bool? visible}) =>
      BlockPreference(id: id, visible: visible ?? this.visible);

  Map<String, dynamic> toJson() => {'id': id.key, 'visible': visible};
}

/// Notifieur global de la configuration des blocs (ordre + visibilité).
final ValueNotifier<List<BlockPreference>> blockPreferencesNotifier =
    ValueNotifier<List<BlockPreference>>(BlockConfigCodec.defaults);

/// Sérialisation / normalisation de la liste des préférences de blocs.
///
/// Garantit :
/// - l'absence de doublons,
/// - l'ajout des nouveaux blocs (ex. `hydration`) s'ils manquent,
/// - qu'au moins un bloc reste visible (requis par `NavigationBar`).
class BlockConfigCodec {
  const BlockConfigCodec._();

  static const List<BlockPreference> defaults = [
    BlockPreference(id: AppBlockId.sleep, visible: true),
    BlockPreference(id: AppBlockId.weight, visible: true),
    BlockPreference(id: AppBlockId.diet, visible: true),
    BlockPreference(id: AppBlockId.hydration, visible: true),
  ];

  static List<BlockPreference> decode(String raw) {
    if (raw.trim().isEmpty) return List<BlockPreference>.from(defaults);
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return List<BlockPreference>.from(defaults);

      final seen = <AppBlockId>{};
      final result = <BlockPreference>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final id = AppBlockId.fromKey('${item['id'] ?? ''}');
        if (id == null || !seen.add(id)) continue;
        final visible = item['visible'] is bool ? item['visible'] as bool : true;
        result.add(BlockPreference(id: id, visible: visible));
      }
      for (final fallback in defaults) {
        if (seen.add(fallback.id)) {
          result.add(fallback);
        }
      }
      if (!result.any((p) => p.visible)) {
        result[0] = result[0].copyWith(visible: true);
      }
      return result;
    } catch (_) {
      return List<BlockPreference>.from(defaults);
    }
  }

  static String encode(List<BlockPreference> prefs) =>
      jsonEncode([for (final p in prefs) p.toJson()]);
}
