import 'package:flutter/material.dart';

import '../../core/models/period.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../data/database/app_database.dart';
import '../../l10n/l10n.dart';
import '../block_page.dart';
import 'weight_form.dart';

/// Feuille basse de gestion des pesées : liste toutes les entrées et permet
/// de les modifier (appui) ou de les supprimer (une à la fois ou plusieurs
/// via le mode sélection).
Future<void> showWeightEntriesSheet(
  BuildContext context, {
  required AppDatabase database,
  required VoidCallback onChanged,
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
    builder: (context) => _WeightEntriesSheet(
      database: database,
      onChanged: onChanged,
    ),
  );
}

class _WeightEntriesSheet extends StatefulWidget {
  const _WeightEntriesSheet({required this.database, required this.onChanged});

  final AppDatabase database;
  final VoidCallback onChanged;

  @override
  State<_WeightEntriesSheet> createState() => _WeightEntriesSheetState();
}

class _WeightEntriesSheetState extends State<_WeightEntriesSheet> {
  List<WeightEntry> _entries = const [];
  final Set<int> _selected = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entries = await widget.database.allWeightEntries();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _selected.removeWhere((id) => !entries.any((e) => e.id == id));
      _loaded = true;
    });
  }

  void _edit(WeightEntry entry) async {
    await showBlockFormSheet(
      context,
      title: context.l10n.editWeighIn,
      form: WeightForm(
        database: widget.database,
        day: entry.day,
        onSaved: _handleChanged,
      ),
    );
  }

  void _handleChanged() {
    _load();
    widget.onChanged();
  }

  Future<void> _confirmDelete(WeightEntry entry) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteThisWeighIn),
        content: Text(l10n.weightEntryInfo(
          formatDate(entry.day),
          formatNumber(entry.weightKg),
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onError,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await widget.database.deleteWeightEntry(entry.id);
    _handleChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.weighInDeleted(formatDate(entry.day)))),
    );
  }

  Future<void> _confirmDeleteSelected() async {
    final count = _selected.length;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteEntriesQuestion(count)),
        content: Text(l10n.irreversible),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onError,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    for (final id in _selected) {
      await widget.database.deleteWeightEntry(id);
    }
    _handleChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.entriesDeleted(count))),
    );
  }

  Future<void> _showOptions() async {
    final l10n = context.l10n;
    final action = await showModalBottomSheet<ActionSelection>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add),
              title: Text(l10n.addWeighIn),
              onTap: () => Navigator.of(context).pop(ActionSelection.add),
            ),
            if (_entries.isNotEmpty) ...[
              ListTile(
                leading: const Icon(Icons.manage_search),
                title: Text(l10n.manageMultiple),
                onTap: () => Navigator.of(context).pop(ActionSelection.manage),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(l10n.deleteAll),
                onTap: () =>
                    Navigator.of(context).pop(ActionSelection.deleteAll),
              ),
            ],
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case ActionSelection.add:
        showBlockFormSheet(
          context,
          title: l10n.newWeighIn,
          form: WeightForm(
            database: widget.database,
            day: dateOnly(DateTime.now()),
            onSaved: _handleChanged,
          ),
        );
      case ActionSelection.manage:
        setState(() {
          _selected
            ..removeWhere((id) => !_entries.any((e) => e.id == id))
            ..addAll(_entries.map((e) => e.id));
        });
      case ActionSelection.deleteAll:
        _confirmDeleteSelected();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return FractionallySizedBox(
      heightFactor: 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.myWeighIns,
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (_entries.isNotEmpty)
                  IconButton(
                    onPressed: () {
                      setState(() {
                        if (_selected.isNotEmpty) {
                          _selected.clear();
                        } else {
                          _selected.addAll(_entries.map((e) => e.id));
                        }
                      });
                    },
                    icon: Icon(
                      _selected.isNotEmpty
                          ? Icons.close
                          : Icons.select_all_outlined,
                    ),
                    tooltip: _selected.isNotEmpty
                        ? l10n.deselectAll
                        : l10n.selectMultiple,
                    color: AppColors.textSecondary,
                  ),
                IconButton(
                  onPressed: _showOptions,
                  icon: const Icon(Icons.more_vert),
                  color: AppColors.textSecondary,
                  tooltip: l10n.options,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (_selected.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _confirmDeleteSelected,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: AppColors.onError,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(l10n.deleteSelectedCount(_selected.length)),
                ),
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: !_loaded
                ? const Center(child: CircularProgressIndicator())
                : _entries.isEmpty
                    ? Center(
                        child: Text(
                          l10n.noWeighInsYet,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                        itemCount: _entries.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          final entry = _entries[index];
                          return _entryTile(entry);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _entryTile(WeightEntry entry) {
    final selecting = _selected.isNotEmpty;
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      tileColor: _selected.contains(entry.id)
          ? AppColors.primaryContainer
          : AppColors.surface,
      leading: selecting
          ? Checkbox(
              value: _selected.contains(entry.id),
              activeColor: AppColors.primary,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _selected.add(entry.id);
                  } else {
                    _selected.remove(entry.id);
                  }
                });
              },
            )
          : Icon(Icons.monitor_weight_outlined,
                color: AppColors.primary),
      title: Text(
        formatDate(entry.day),
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
      ),
      subtitle: Text(
        '${formatNumber(entry.weightKg)} kg',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
      ),
      onTap: selecting
          ? () {
              setState(() {
                if (!_selected.remove(entry.id)) _selected.add(entry.id);
              });
            }
          : () => _edit(entry),
      trailing: selecting
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => _edit(entry),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  color: AppColors.textSecondary,
                  tooltip: context.l10n.edit,
                ),
                IconButton(
                  onPressed: () => _confirmDelete(entry),
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: AppColors.error,
                  tooltip: context.l10n.delete,
                ),
              ],
            ),
    );
  }
}

enum ActionSelection { add, manage, deleteAll }