import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/theme/account_preferences.dart';
import '../../l10n/l10n.dart';
import '../database/app_database.dart';
import 'backup_service.dart';

/// Orchestre la sélection d'un fichier JSON, sa validation et sa restauration
/// dans [database] avec retours visuels localisés.
///
/// Retourne `true` si la sauvegarde a été importée, `false` si annulée ou en
/// cas d'erreur.
Future<bool> pickAndImportBackup(
  BuildContext context, {
  required AppDatabase database,
  bool confirmBeforeOverwrite = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final files = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['json'],
  );
  if (files.isEmpty) return false;

  final Uint8List bytes;
  try {
    bytes = await files.first.readAsBytes();
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.cannotReadFile)));
    return false;
  }

  final Map<String, dynamic> json;
  try {
    json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.invalidJson)));
    return false;
  }

  if (confirmBeforeOverwrite) {
    if (!context.mounted) return false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.importBackupQuestion),
        content: Text(l10n.importWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.importBackup),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
  }

  try {
    await BackupService(database).importBackup(json);
  } on FormatException catch (e) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n.importFailed(BackupService.importErrorMessage(e, l10n)),
        ),
      ),
    );
    return false;
  }

  await applyAccountPreferences(database);
  return true;
}
