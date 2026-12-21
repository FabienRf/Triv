import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';
import 'backup_service.dart';

/// Service de sauvegarde automatique planifiée avec rotation stricte.
///
/// Conserve au maximum [maxBackups] fichiers (2 par défaut) afin d'avoir
/// toujours une version précédente saine en cas de problème lors d'une
/// sauvegarde, tout en supprimant les versions plus anciennes.
class AutoBackupService {
  AutoBackupService({
    required AppDatabase database,
    Directory? directory,
    DateTime Function()? clock,
  })  : _database = database,
        _directory = directory,
        _clock = clock ?? DateTime.now;

  static const int maxBackups = 2;
  static const Duration backupInterval = Duration(hours: 24);
  static const String _filePrefix = 'triv_autobackup_';
  static const String _fileSuffix = '.json';

  final AppDatabase _database;
  final Directory? _directory;
  final DateTime Function() _clock;

  Future<Directory> _resolveDir() async {
    if (_directory != null) {
      if (!await _directory.exists()) {
        await _directory.create(recursive: true);
      }
      return _directory;
    }
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'auto_backups'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Liste les sauvegardes automatiques existantes, de la plus récente à la
  /// plus ancienne.
  Future<List<File>> listBackups() async {
    final dir = await _resolveDir();
    final files = <File>[];
    await for (final entity in dir.list()) {
      if (entity is File) {
        final name = p.basename(entity.path);
        if (name.startsWith(_filePrefix) && name.endsWith(_fileSuffix)) {
          files.add(entity);
        }
      }
    }
    files.sort(
      (a, b) => p.basename(b.path).compareTo(p.basename(a.path)),
    );
    return files;
  }

  /// Exécute une sauvegarde automatique si activée et si l'intervalle
  /// [backupInterval] est écoulé depuis la dernière sauvegarde.
  ///
  /// Retourne le fichier créé, ou `null` si aucune sauvegarde n'était due.
  Future<File?> runIfDue() async {
    final enabled = await _database.getAutoBackupEnabled();
    if (!enabled) return null;

    final lastRaw = await _database.getLastAutoBackupAt();
    if (lastRaw.isNotEmpty) {
      final last = DateTime.tryParse(lastRaw);
      if (last != null && _clock().difference(last) < backupInterval) {
        return null;
      }
    }
    return runBackupNow();
  }

  /// Crée une nouvelle sauvegarde automatique et supprime les anciennes
  /// versions au-delà de [maxBackups].
  Future<File> runBackupNow() async {
    final dir = await _resolveDir();
    final now = _clock();
    final stamp = '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}_'
        '${now.millisecond.toString().padLeft(3, '0')}';

    final targetPath = p.join(dir.path, '$_filePrefix$stamp$_fileSuffix');
    final tempFile = File('$targetPath.tmp');
    final data = await BackupService(_database).exportJson();
    await tempFile.writeAsString(BackupService.encodeJson(data), flush: true);
    final finalFile = await tempFile.rename(targetPath);

    await _database.setLastAutoBackupAt(now.toIso8601String());
    await _pruneOldBackups();
    return finalFile;
  }

  Future<void> _pruneOldBackups() async {
    final files = await listBackups();
    for (final old in files.skip(maxBackups)) {
      if (await old.exists()) {
        await old.delete();
      }
    }
  }
}
