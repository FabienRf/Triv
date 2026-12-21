import 'package:flutter/material.dart';

import '../core/models/block_config.dart';
import '../core/theme/app_colors.dart';
import '../data/database/app_database.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';

/// Feuille de personnalisation permettant de réordonner et masquer/afficher
/// les blocs de suivi.
Future<void> showBlockCustomizationSheet(
  BuildContext context, {
  required AppDatabase database,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => _BlockCustomizationSheet(database: database),
  );
}

class _BlockCustomizationSheet extends StatefulWidget {
  const _BlockCustomizationSheet({required this.database});

  final AppDatabase database;

  @override
  State<_BlockCustomizationSheet> createState() =>
      _BlockCustomizationSheetState();
}

class _BlockCustomizationSheetState extends State<_BlockCustomizationSheet> {
  late List<BlockPreference> _items =
      List<BlockPreference>.from(blockPreferencesNotifier.value);

  Future<void> _persist() async {
    blockPreferencesNotifier.value = List<BlockPreference>.unmodifiable(_items);
    await widget.database.setBlockConfig(BlockConfigCodec.encode(_items));
  }

  String _label(AppBlockId id, AppLocalizations l10n) => switch (id) {
        AppBlockId.sleep => l10n.sleep,
        AppBlockId.weight => l10n.weight,
        AppBlockId.diet => l10n.nutrition,
        AppBlockId.hydration => l10n.hydration,
      };

  IconData _icon(AppBlockId id) => switch (id) {
        AppBlockId.sleep => Icons.bedtime_outlined,
        AppBlockId.weight => Icons.monitor_weight_outlined,
        AppBlockId.diet => Icons.restaurant_outlined,
        AppBlockId.hydration => Icons.water_drop_outlined,
      };

  int get _visibleCount => _items.where((e) => e.visible).length;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.customizeBlocks,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _items = List<BlockPreference>.from(
                      BlockConfigCodec.defaults,
                    );
                  });
                  _persist();
                },
                child: Text(l10n.resetOrder),
              ),
            ],
          ),
          Text(
            l10n.customizeBlocksHint,
            style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (newIndex > oldIndex) newIndex--;
                final item = _items.removeAt(oldIndex);
                _items.insert(newIndex, item);
              });
              _persist();
            },
            itemBuilder: (context, index) {
              final pref = _items[index];
              final canDisable = !pref.visible || _visibleCount > 1;
              return ListTile(
                key: ValueKey('block-pref-${pref.id.key}'),
                leading: Icon(_icon(pref.id), color: AppColors.primary),
                title: Text(_label(pref.id, l10n)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: pref.visible,
                      onChanged: canDisable
                          ? (val) {
                              setState(() {
                                _items[index] = pref.copyWith(visible: val);
                              });
                              _persist();
                            }
                          : null,
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.drag_handle),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
