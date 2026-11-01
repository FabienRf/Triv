import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../data/backup/backup_service.dart';
import '../data/database/app_database.dart';
import '../l10n/l10n.dart';
import 'home_page.dart';

/// Premier lancement : demande le prénom (stocké dans la table `account`,
/// donc inclus dans les exports/imports) et propose d'importer une
/// sauvegarde existante.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final TextEditingController _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final name = _controller.text.trim();
    if (name.isEmpty || _saving) return;

    setState(() => _saving = true);
    await widget.database.setAccountName(name);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => HomePage(database: widget.database)),
    );
  }

  Future<void> _import() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (files.isEmpty) return;

    final Uint8List bytes;
    try {
      bytes = await files.first.readAsBytes();
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.cannotReadFile)),
      );
      return;
    }

    Map<String, dynamic> json;
    try {
      json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.invalidJson)),
      );
      return;
    }

    try {
      await BackupService(widget.database).importBackup(json);
    } on FormatException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.importFailed(
              BackupService.importErrorMessage(e, l10n),
            ),
          ),
        ),
      );
      return;
    }

    // Le prénom importé (le cas échéant) est rechargé côté accueil ;
    // sinon on garde la saisie locale.
    if (_controller.text.trim().isNotEmpty) {
      await widget.database.setAccountName(_controller.text.trim());
    }
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => HomePage(database: widget.database)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.emoji_emotions_outlined,
                        size: 40,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.welcome,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.howToCallYou,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _continue(),
                    decoration: InputDecoration(
                      labelText: l10n.firstName,
                      hintText: l10n.yourFirstName,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _continue,
                    child: Text(_saving ? l10n.saving : l10n.getStarted),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _saving ? null : _import,
                    icon: const Icon(Icons.file_upload_outlined),
                    label: Text(l10n.importBackup),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}