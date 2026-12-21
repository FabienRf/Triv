import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/models/period.dart';
import '../../data/database/app_database.dart';

/// Service local de capture, importation et stockage des photos alimentaires.
///
/// Les photos sont compressées et copiées dans le dossier privé de
/// l'application (`<documents>/food_photos/YYYY-MM-DD/`). Elles sont
/// rattachées uniquement au jour avec leur heure naturelle de prise (`HH:mm`),
/// sans lien ni contrainte vis-à-vis des repas saisis.
class FoodPhotoService {
  FoodPhotoService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Formate une heure en `HH:mm`.
  static String formatTimeOfDay(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String _dayFolderName(DateTime day) {
    final y = day.year.toString().padLeft(4, '0');
    final m = day.month.toString().padLeft(2, '0');
    final d = day.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Capture ou importe une image, la sauvegarde localement et l'enregistre
  /// en base sur [day]. Retourne `null` si l'utilisateur annule.
  Future<FoodPhoto?> pickAndSave({
    required AppDatabase database,
    required DateTime day,
    required ImageSource source,
  }) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final now = DateTime.now();
    final time = formatTimeOfDay(now);
    final normalizedDay = dateOnly(day);

    final docsDir = await getApplicationDocumentsDirectory();
    final folder = Directory(
      p.join(docsDir.path, 'food_photos', _dayFolderName(normalizedDay)),
    );
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final rawExt = p.extension(picked.path).toLowerCase();
    final ext = (rawExt == '.png' || rawExt == '.webp' || rawExt == '.heic')
        ? rawExt
        : '.jpg';
    final fileName = 'photo_${now.microsecondsSinceEpoch}$ext';
    final targetPath = p.join(folder.path, fileName);

    final savedFile = await File(picked.path).copy(targetPath);

    return database.addFoodPhoto(
      day: normalizedDay,
      time: time,
      path: savedFile.path,
    );
  }

  /// Supprime une photo de la base et efface le fichier local associé.
  Future<void> deletePhoto({
    required AppDatabase database,
    required FoodPhoto photo,
  }) async {
    await database.deleteFoodPhoto(photo.id);
    try {
      final file = File(photo.path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Le fichier a peut-être déjà été supprimé hors de l'application.
    }
  }
}
