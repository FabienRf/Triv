import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/models/period.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formats.dart';
import '../../data/database/app_database.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'diet_utils.dart';
import 'food_photo_service.dart';

enum _PhotoMenuAction { camera, gallery, viewAll }

String _foodPhotoDayHeading(DateTime day, AppLocalizations l10n) {
  final d = dateOnly(day);
  final today = dateOnly(DateTime.now());
  final yesterday = today.subtract(const Duration(days: 1));
  final longDate = formatDateLong(d);
  if (d == today) return '${l10n.todayBadge} · $longDate';
  if (d == yesterday) return '${l10n.yesterdayLabel} · $longDate';
  if (longDate.isEmpty) return longDate;
  return '${longDate[0].toUpperCase()}${longDate.substring(1)}';
}

/// Section compacte « Photos du jour » affichée sur la page Alimentation :
/// compteur, bouton caméra rapide, petit menu `⋯`, tuile d'ajout en pointillé
/// et bandeau horizontal des vignettes du jour sélectionné.
class FoodPhotosStrip extends StatelessWidget {
  const FoodPhotosStrip({
    super.key,
    required this.photos,
    required this.totalCount,
    required this.selectedDay,
    required this.onTakePhoto,
    required this.onPickGallery,
    required this.onOpenAllPhotos,
    required this.onOpenPhoto,
  });

  final List<FoodPhoto> photos;
  final int totalCount;
  final DateTime selectedDay;
  final VoidCallback onTakePhoto;
  final VoidCallback onPickGallery;
  final VoidCallback onOpenAllPhotos;
  final void Function(int index) onOpenPhoto;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      l10n.photosOfDay,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${photos.length}',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onTakePhoto,
              icon: const Icon(Icons.photo_camera_outlined, size: 20),
              color: AppColors.primary,
              tooltip: l10n.takePhoto,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            ),
            PopupMenuButton<_PhotoMenuAction>(
              tooltip: l10n.photosMenuTooltip,
              icon: Icon(
                Icons.more_horiz,
                size: 20,
                color: AppColors.textSecondary,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 210),
              color: AppColors.surface,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: AppColors.outlineVariant),
              ),
              onSelected: (action) {
                switch (action) {
                  case _PhotoMenuAction.camera:
                    onTakePhoto();
                  case _PhotoMenuAction.gallery:
                    onPickGallery();
                  case _PhotoMenuAction.viewAll:
                    onOpenAllPhotos();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: _PhotoMenuAction.camera,
                  child: Row(
                    children: [
                      Icon(
                        Icons.photo_camera_outlined,
                        size: 19,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n.takePhoto,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: _PhotoMenuAction.gallery,
                  child: Row(
                    children: [
                      Icon(
                        Icons.photo_library_outlined,
                        size: 19,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n.chooseFromGallery,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(height: 8),
                PopupMenuItem(
                  value: _PhotoMenuAction.viewAll,
                  child: Row(
                    children: [
                      Icon(
                        Icons.grid_view_outlined,
                        size: 19,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n.allPhotosCount(totalCount),
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: SizedBox(
            height: 80,
            child: photos.isEmpty
                ? Row(
                    children: [
                      _AddPhotoTile(
                        label: l10n.photoShortLabel,
                        onTap: onTakePhoto,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.noPhotoForDay,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.noPhotoForDayHint,
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: photos.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _AddPhotoTile(
                          label: l10n.photoShortLabel,
                          onTap: onTakePhoto,
                        );
                      }
                      final photoIndex = index - 1;
                      final photo = photos[photoIndex];
                      return SizedBox(
                        width: 80,
                        height: 80,
                        child: _FoodPhotoTile(
                          photo: photo,
                          onTap: () => onOpenPhoto(photoIndex),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: Material(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: CustomPaint(
            painter: _DashedBorderPainter(
              color: AppColors.outlineVariant,
              radius: 8,
              strokeWidth: 1.2,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.photo_camera_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 10.5,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(strokeWidth / 2);

    final path = Path()..addRRect(rrect);
    const dashLength = 5.0;
    const gapLength = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth;
}

class _FoodPhotoTile extends StatelessWidget {
  const _FoodPhotoTile({required this.photo, required this.onTap});

  final FoodPhoto photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final timeLabel = photo.time.isNotEmpty ? formatMealTime(photo.time) : '';

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Material(
        color: AppColors.surfaceContainerHigh,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(
                File(photo.path),
                fit: BoxFit.cover,
                cacheWidth: 320,
                errorBuilder: (_, _, _) => Container(
                  color: AppColors.surfaceContainerHigh,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: 24,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                  ),
                ),
              ),
              if (timeLabel.isNotEmpty)
                Positioned(
                  left: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xB8121213),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      timeLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ouvre la galerie complète de toutes les photos alimentaires, rangées par jour.
Future<void> showFoodPhotosGalleryPage(
  BuildContext context, {
  required AppDatabase database,
  required FoodPhotoService photoService,
  required DateTime initialDay,
  required VoidCallback onChanged,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => FoodPhotosGalleryPage(
        database: database,
        photoService: photoService,
        initialDay: initialDay,
        onChanged: onChanged,
      ),
    ),
  );
}

class FoodPhotosGalleryPage extends StatefulWidget {
  const FoodPhotosGalleryPage({
    super.key,
    required this.database,
    required this.photoService,
    required this.initialDay,
    required this.onChanged,
  });

  final AppDatabase database;
  final FoodPhotoService photoService;
  final DateTime initialDay;
  final VoidCallback onChanged;

  @override
  State<FoodPhotosGalleryPage> createState() => _FoodPhotosGalleryPageState();
}

class _FoodPhotosGalleryPageState extends State<FoodPhotosGalleryPage> {
  List<FoodPhoto> _photos = const [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final photos = await widget.database.allFoodPhotos();
    if (!mounted) return;
    setState(() {
      _photos = photos;
      _loaded = true;
    });
  }

  Future<void> _addPhoto(ImageSource source) async {
    final l10n = context.l10n;
    try {
      final saved = await widget.photoService.pickAndSave(
        database: widget.database,
        day: widget.initialDay,
        source: source,
      );
      if (saved == null) return;
      await _load();
      widget.onChanged();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.photoAddedForDay(formatDateLong(saved.day))),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.photoError)),
      );
    }
  }

  Future<void> _openViewer(List<FoodPhoto> dayPhotos, int index) async {
    await showFoodPhotoViewerPage(
      context,
      photos: dayPhotos,
      initialIndex: index,
      onDelete: (photo) async {
        await widget.photoService.deletePhoto(
          database: widget.database,
          photo: photo,
        );
        widget.onChanged();
        await _load();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    // Groupement strictement par jour (ordre décroissant).
    final grouped = <DateTime, List<FoodPhoto>>{};
    for (final p in _photos) {
      final d = dateOnly(p.day);
      grouped.putIfAbsent(d, () => <FoodPhoto>[]).add(p);
    }
    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.foodPhotosTitle),
        actions: [
          IconButton(
            onPressed: () => _addPhoto(ImageSource.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            color: AppColors.primary,
            tooltip: l10n.takePhoto,
          ),
          PopupMenuButton<_PhotoMenuAction>(
            tooltip: l10n.photosMenuTooltip,
            icon: const Icon(Icons.more_vert),
            color: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: AppColors.outlineVariant),
            ),
            onSelected: (action) {
              if (action == _PhotoMenuAction.camera) {
                _addPhoto(ImageSource.camera);
              } else if (action == _PhotoMenuAction.gallery) {
                _addPhoto(ImageSource.gallery);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _PhotoMenuAction.camera,
                child: Row(
                  children: [
                    Icon(
                      Icons.photo_camera_outlined,
                      size: 19,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Text(l10n.takePhoto),
                  ],
                ),
              ),
              PopupMenuItem(
                value: _PhotoMenuAction.gallery,
                child: Row(
                  children: [
                    Icon(
                      Icons.photo_library_outlined,
                      size: 19,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 10),
                    Text(l10n.chooseFromGallery),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _photos.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.photo_library_outlined,
                            size: 36,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.noPhotosYet,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: () => _addPhoto(ImageSource.camera),
                            icon: const Icon(Icons.photo_camera_outlined, size: 18),
                            label: Text(l10n.takePhoto),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    Text(
                      l10n.photosGroupedByDaySummary(_photos.length),
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final day in sortedDays) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _foodPhotoDayHeading(day, l10n),
                              style: textTheme.titleSmall?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            l10n.photosCountLabel(grouped[day]!.length),
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: grouped[day]!.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                          childAspectRatio: 1,
                        ),
                        itemBuilder: (context, idx) {
                          final dayPhotos = grouped[day]!;
                          return _FoodPhotoTile(
                            photo: dayPhotos[idx],
                            onTap: () => _openViewer(dayPhotos, idx),
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                    ],
                  ],
                ),
    );
  }
}

/// Visionneuse plein écran des photos d'une journée, avec zoom et suppression.
Future<void> showFoodPhotoViewerPage(
  BuildContext context, {
  required List<FoodPhoto> photos,
  required int initialIndex,
  required Future<void> Function(FoodPhoto photo) onDelete,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => FoodPhotoViewerPage(
        photos: photos,
        initialIndex: initialIndex,
        onDelete: onDelete,
      ),
    ),
  );
}

class FoodPhotoViewerPage extends StatefulWidget {
  const FoodPhotoViewerPage({
    super.key,
    required this.photos,
    required this.initialIndex,
    required this.onDelete,
  });

  final List<FoodPhoto> photos;
  final int initialIndex;
  final Future<void> Function(FoodPhoto photo) onDelete;

  @override
  State<FoodPhotoViewerPage> createState() => _FoodPhotoViewerPageState();
}

class _FoodPhotoViewerPageState extends State<FoodPhotoViewerPage> {
  late List<FoodPhoto> _photos;
  late PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _photos = [...widget.photos];
    _index = widget.initialIndex.clamp(0, _photos.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete() async {
    final l10n = context.l10n;
    final photo = _photos[_index];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deletePhotoQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deletePhotoButton),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await widget.onDelete(photo);
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _photos.removeAt(_index);
    });
    messenger.showSnackBar(SnackBar(content: Text(l10n.photoDeleted)));

    if (_photos.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    final nextIndex = _index.clamp(0, _photos.length - 1);
    setState(() => _index = nextIndex);
    _controller.jumpToPage(nextIndex);
  }

  void _step(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= _photos.length) return;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = _photos[_index];
    final timeLabel =
        current.time.isNotEmpty ? formatMealTime(current.time) : '';
    final subParts = <String>[
      if (timeLabel.isNotEmpty) timeLabel,
      '${_index + 1} / ${_photos.length}',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0D0C),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  _DarkCircleButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          _foodPhotoDayHeading(current.day, l10n),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFF4F6F5),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subParts.join(' · '),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _DarkCircleButton(
                    icon: Icons.delete_outline,
                    background: const Color(0x30FF6464),
                    color: const Color(0xFFFFB4AB),
                    tooltip: l10n.deletePhotoButton,
                    onTap: _confirmDelete,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PageView.builder(
                    controller: _controller,
                    itemCount: _photos.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, idx) {
                      final photo = _photos[idx];
                      return InteractiveViewer(
                        minScale: 1,
                        maxScale: 4,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.file(
                                File(photo.path),
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => Container(
                                  width: 240,
                                  height: 240,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1C2522),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.broken_image_outlined,
                                        color: Color(0xFFA8B3AE),
                                        size: 40,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        l10n.photoFileMissing,
                                        style: const TextStyle(
                                          color: Color(0xFFA8B3AE),
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (_index > 0)
                    Positioned(
                      left: 10,
                      child: _DarkCircleButton(
                        icon: Icons.chevron_left,
                        background: const Color(0x88000000),
                        borderColor: Colors.white24,
                        onTap: () => _step(-1),
                      ),
                    ),
                  if (_index < _photos.length - 1)
                    Positioned(
                      right: 10,
                      child: _DarkCircleButton(
                        icon: Icons.chevron_right,
                        background: const Color(0x88000000),
                        borderColor: Colors.white24,
                        onTap: () => _step(1),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Text(
                l10n.photoStoredForDay(formatDate(current.day)),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkCircleButton extends StatelessWidget {
  const _DarkCircleButton({
    required this.icon,
    required this.onTap,
    this.background = const Color(0x1FFFFFFF),
    this.color = Colors.white,
    this.borderColor,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color background;
  final Color color;
  final Color? borderColor;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: background,
      shape: CircleBorder(
        side: borderColor != null
            ? BorderSide(color: borderColor!)
            : BorderSide.none,
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: button) : button;
  }
}
