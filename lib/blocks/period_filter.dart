import 'package:flutter/material.dart';

import '../core/models/period.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formats.dart';
import '../l10n/l10n.dart';

enum _SheetItem { customStart }

/// Bouton période partagé par les blocs (1 mois / 6 mois / 1 an / tout) :
/// tapé, il ouvre une bottom sheet de sélection avec un choix de date de
/// départ personnalisée.
class PeriodFilterBar extends StatefulWidget {
  const PeriodFilterBar({
    super.key,
    this.initial = Period.month,
    this.onChanged,
    this.showCustomStart = false,
    this.customStart,
    this.onCustomStart,
    this.onClearCustomStart,
  });

  final Period initial;
  final ValueChanged<Period>? onChanged;
  final bool showCustomStart;

  /// Date de départ personnalisée choisie (non nulle = mode personnalisé).
  final DateTime? customStart;
  final ValueChanged<DateTime>? onCustomStart;
  final VoidCallback? onClearCustomStart;

  @override
  State<PeriodFilterBar> createState() => _PeriodFilterBarState();
}

class _PeriodFilterBarState extends State<PeriodFilterBar> {
  late Period _selected = widget.initial;

  String get _label {
    if (widget.customStart != null) {
      return context.l10n.sinceDate(formatDate(widget.customStart!));
    }
    return periodName(_selected, context.l10n);
  }

  Future<void> _openPicker() async {
    final result = await showModalBottomSheet<_SheetItem>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          final customActive = widget.customStart != null;
          final l10n = sheetCtx.l10n;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: SafeArea(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final period in Period.values)
                    ChoiceChip(
                      label: Text(periodName(period, l10n)),
                      selected: !customActive && _selected == period,
                      showCheckmark: false,
                      backgroundColor: AppColors.surfaceVariant,
                      selectedColor: AppColors.primaryContainer,
                      side: BorderSide(
                        color: !customActive && _selected == period
                            ? AppColors.primary
                            : AppColors.outlineVariant,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        color: !customActive && _selected == period
                            ? AppColors.onPrimaryContainer
                            : AppColors.textPrimary,
                      ),
                      onSelected: (_) {
                        setSheetState(() {});
                        setState(() => _selected = period);
                        widget.onChanged?.call(period);
                        widget.onClearCustomStart?.call();
                        Navigator.of(sheetCtx).pop();
                      },
                    ),
                  if (widget.showCustomStart && customActive)
                    InputChip(
                      label: Text(
                        l10n.fromDate(formatDate(widget.customStart!)),
                      ),
                      selected: true,
                      deleteIconColor: AppColors.onPrimaryContainer,
                      backgroundColor: AppColors.primaryContainer,
                      labelStyle: TextStyle(
                        fontSize: 13,
                        color: AppColors.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                      onDeleted: () {
                        setSheetState(() {});
                        widget.onClearCustomStart?.call();
                        Navigator.of(sheetCtx).pop();
                      },
                    )
                  else if (widget.showCustomStart)
                    ActionChip(
                      avatar: Icon(
                        Icons.calendar_month_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      label: Text(l10n.customPeriod),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () =>
                          Navigator.of(sheetCtx).pop(_SheetItem.customStart),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (result == _SheetItem.customStart) {
      if (!mounted) return;
      final now = DateTime.now();
      final picked = await showDatePicker(
        context: context,
        initialDate: widget.customStart ?? now,
        firstDate: DateTime(2000),
        lastDate: now,
      );
      if (picked != null) widget.onCustomStart?.call(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: FilledButton.tonalIcon(
        onPressed: _openPicker,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.surfaceContainerHigh,
          foregroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: AppColors.outlineVariant),
          ),
        ),
        icon: Icon(
          widget.customStart != null
              ? Icons.calendar_month
              : Icons.calendar_month_outlined,
          size: 18,
        ),
        label: Text(_label),
      ),
    );
  }
}