import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/l10n/app_locale.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formats.dart';
import '../data/backup/auto_backup_service.dart';
import '../data/backup/backup_service.dart';
import '../data/backup/backup_ui_helper.dart';
import '../data/database/app_database.dart';
import '../l10n/l10n.dart';
import 'block_customization_sheet.dart';

/// Version de l'application (synchronisée avec pubspec.yaml).
const String appVersion = '4.0';

/// Paramètres : prénom, apparence (thème sombre, couleur principale), langue
/// de l'application et export / import complet des données (fichier JSON
/// unique contenant toutes les tables).
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

/// Teintes proposées pour la couleur principale. Elles reprennent des
/// teintes usuelles de Material : elles restent lisibles une fois dérivées
/// par [PrimaryPalette.fromBase].
const List<Color> kPrimaryColorChoices = [
  Color(0xFF006A60), // vert-bleu d'origine
  Color(0xFF1B6E3C), // vert
  Color(0xFF7D5260), // prune
  Color(0xFF6750A4), // violet
  Color(0xFF1F5FA9), // bleu
  Color(0xFF0F6E78), // cyan
  Color(0xFF8A5100), // ambre
  Color(0xFF984061), // magenta
  Color(0xFF8C4A2F), // terracotta
  Color(0xFF455A64), // ardoise
];

class _SettingsPageState extends State<SettingsPage> {
  String _name = '';
  bool _autoBackupEnabled = false;
  String _lastAutoBackupAt = '';
  bool _runningAutoBackup = false;

  BackupService get _backup => BackupService(widget.database);
  AutoBackupService get _autoBackup =>
      AutoBackupService(database: widget.database);

  @override
  void initState() {
    super.initState();
    _refreshName();
    _refreshAutoBackup();
  }

  Future<void> _refreshName() async {
    final name = await widget.database.getAccountName();
    if (!mounted) return;
    setState(() => _name = name ?? '');
  }

  Future<void> _refreshAutoBackup() async {
    final enabled = await widget.database.getAutoBackupEnabled();
    final last = await widget.database.getLastAutoBackupAt();
    if (!mounted) return;
    setState(() {
      _autoBackupEnabled = enabled;
      _lastAutoBackupAt = last;
    });
  }

  Future<void> _toggleAutoBackup(bool value) async {
    setState(() => _autoBackupEnabled = value);
    await widget.database.setAutoBackupEnabled(value);
    if (value) {
      await _runAutoBackupNow();
    }
  }

  Future<void> _runAutoBackupNow() async {
    if (_runningAutoBackup) return;
    setState(() => _runningAutoBackup = true);
    try {
      await _autoBackup.runBackupNow();
      final backups = await _autoBackup.listBackups();
      await _refreshAutoBackup();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.autoBackupDone(backups.length))),
      );
    } finally {
      if (mounted) setState(() => _runningAutoBackup = false);
    }
  }

  Future<void> _changeLanguage(String code) async {
    await widget.database.setLanguage(code);
    if (!mounted) return;
    currentLocale.value = Locale(code);
  }

  /// Applique et persiste la couleur principale choisie (vide = défaut).
  Future<void> _setPrimaryColor(Color? color) async {
    final hex = color == null ? '' : colorToHex(color);
    themePrimaryColor.value = color;
    await widget.database.setPrimaryColor(hex);
  }

  /// Ouvre la palette de choix de la couleur principale.
  Future<void> _pickPrimaryColor() async {
    final l10n = context.l10n;
    final selected = themePrimaryColor.value;
    final result = await showModalBottomSheet<_ColorChoice>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.colorPickerTitle,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final color in kPrimaryColorChoices)
                      _ColorSwatch(
                        key: _ColorSwatch.keyFor(
                          colorToHex(color).replaceFirst('#', ''),
                        ),
                        color: color,
                        selected: selected == color,
                        onTap: () => Navigator.of(sheetContext)
                            .pop(_ColorChoice(color)),
                      ),
                    _ColorSwatch(
                      key: _ColorSwatch.keyFor('default'),
                      color: PrimaryPalette.defaultPalette.lightPrimary,
                      selected: selected == null,
                      defaultLabel: l10n.defaultColor,
                      onTap: () => Navigator.of(sheetContext)
                          .pop(const _ColorChoice(null)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted || result == null) return;
    await _setPrimaryColor(result.color);
  }

  Future<void> _editName() async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: _name);
    final result = await showDialog<String>(
      context: context,
      useSafeArea: true,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.yourFirstName),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.firstName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(l10n.save),
          ),
        ],
      ),
    );

    final name = result?.trim();
    if (name == null || name.isEmpty || !mounted) return;
    await widget.database.setAccountName(name);
    if (!mounted) return;
    setState(() => _name = name);
  }

  Future<void> _export() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final data = await _backup.exportJson();
    final bytes = Uint8List.fromList(utf8.encode(BackupService.encodeJson(data)));

    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';

    final uri = await FilePicker.saveFile(
      dialogTitle: l10n.exportDialogTitle,
      fileName: 'suivi_backup_$stamp.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: bytes,
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          uri == null ? l10n.exportCancelled : l10n.backupExported(uri),
        ),
      ),
    );
  }

  Future<void> _import() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final imported = await pickAndImportBackup(
      context,
      database: widget.database,
      confirmBeforeOverwrite: true,
    );
    if (!imported || !mounted) return;

    await _refreshName();
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.importSuccess)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionTitle(l10n.accountSection),
            Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(l10n.firstName),
                subtitle: Text(_name.isEmpty ? l10n.notProvided : _name),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: _editName,
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle(l10n.appearanceSection),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: Text(l10n.darkTheme),
                    subtitle: Text(l10n.preferDark),
                    value: themeDarkMode.value,
                    onChanged: (value) async {
                      themeDarkMode.value = value;
                      await widget.database.setDarkMode(value);
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: _PrimaryColorPreview(
                      color: AppColors.lightPrimary,
                    ),
                    title: Text(l10n.primaryColor),
                    subtitle: Text(l10n.primaryColorSubtitle),
                    trailing: const Icon(Icons.chevron_right, size: 20),
                    onTap: _pickPrimaryColor,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.dashboard_customize_outlined),
                    title: Text(l10n.customizeBlocks),
                    subtitle: Text(l10n.customizeBlocksSubtitle),
                    trailing: const Icon(Icons.chevron_right, size: 20),
                    onTap: () => showBlockCustomizationSheet(
                      context,
                      database: widget.database,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle(l10n.languageSection),
            Card(
              child: RadioGroup<String>(
                groupValue: currentLocale.value.languageCode,
                onChanged: (code) {
                  if (code != null) _changeLanguage(code);
                },
                child: Column(
                  children: [
                    RadioListTile<String>(
                      value: AppLanguages.french,
                      title: Text(l10n.languageFr),
                    ),
                    RadioListTile<String>(
                      value: AppLanguages.english,
                      title: Text(l10n.languageEn),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle(l10n.dataSection),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.download_outlined),
                    title: Text(l10n.exportBackup),
                    subtitle: Text(l10n.exportBackupSubtitle),
                    onTap: _export,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.upload_outlined),
                    title: Text(l10n.importBackup),
                    subtitle: Text(l10n.importBackupSubtitle),
                    onTap: _import,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.history_outlined),
                    title: Text(l10n.autoBackup),
                    subtitle: Text(
                      _lastAutoBackupAt.isEmpty
                          ? '${l10n.autoBackupSubtitle}\n${l10n.autoBackupNever}'
                          : '${l10n.autoBackupSubtitle}\n${l10n.autoBackupLast(_formatBackupStamp(_lastAutoBackupAt))}',
                    ),
                    value: _autoBackupEnabled,
                    onChanged: _toggleAutoBackup,
                  ),
                  if (_autoBackupEnabled) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.save_outlined),
                      title: Text(l10n.autoBackupNow),
                      trailing: _runningAutoBackup
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right, size: 20),
                      onTap: _runningAutoBackup ? null : _runAutoBackupNow,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'Triv $appVersion - 100% local data',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatBackupStamp(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return '${formatDate(dt)} ${formatTime(dt.hour * 60 + dt.minute)}';
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }
}

/// Choix renvoyé par la palette : `color` nul = revenir à la couleur
/// d'origine. Une annulation du bottom sheet ne renvoie rien du tout.
class _ColorChoice {
  const _ColorChoice(this.color);

  final Color? color;
}

/// Pastille de couleur de la palette, avec une coche sur la couleur active.
class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    super.key,
    required this.color,
    required this.selected,
    required this.onTap,
    this.defaultLabel,
  });

  /// Clé stable d'une pastille (utilisée par les tests) : par exemple
  /// `primary-color-7D5260`, ou `primary-color-default`.
  static Key keyFor(String id) => ValueKey('primary-color-$id');

  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final String? defaultLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: defaultLabel ?? colorToHex(color),
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.outlineVariant,
                  width: selected ? 3 : 1,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : null,
            ),
            if (defaultLabel != null) ...[
              const SizedBox(height: 6),
              Text(
                defaultLabel!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Vignette de la couleur active, affichée dans la ligne de réglage.
class _PrimaryColorPreview extends StatelessWidget {
  const _PrimaryColorPreview({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.outlineVariant),
      ),
    );
  }
}