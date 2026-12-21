import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suivi/blocks/diet/diet_block_page.dart';
import 'package:suivi/blocks/diet/food_photos_widgets.dart';
import 'package:suivi/core/models/period.dart';
import 'package:suivi/core/theme/app_theme.dart';
import 'package:suivi/data/database/app_database.dart';
import 'package:suivi/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('les photos sont rangees uniquement par jour avec leur propre heure',
      () async {
    final today = dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));

    await db.addFoodPhoto(day: today, time: '14:23', path: '/tmp/a.jpg');
    await db.addFoodPhoto(day: today, time: '09:07', path: '/tmp/b.jpg');
    await db.addFoodPhoto(day: yesterday, time: '20:41', path: '/tmp/c.jpg');

    final todayPhotos = await db.foodPhotosForDay(today);
    expect(todayPhotos.length, 2);
    expect(todayPhotos.map((p) => p.time).toList(), ['09:07', '14:23']);

    final allPhotos = await db.allFoodPhotos();
    expect(allPhotos.length, 3);
    expect(allPhotos.first.day, today);
    expect(allPhotos.last.day, yesterday);
    expect(await db.totalFoodPhotosCount(), 3);

    final weekPhotos = await db.foodPhotosBetween(yesterday, today);
    expect(weekPhotos.length, 3);

    await db.deleteFoodPhoto(todayPhotos.first.id);
    expect(await db.totalFoodPhotosCount(), 2);
  });

  testWidgets('DietBlockPage affiche la section Photos du jour et son menu',
      (tester) async {
    final today = dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));

    await db.addFoodPhoto(day: today, time: '08:15', path: '/nonexistent/1.jpg');
    await db.addFoodPhoto(day: today, time: '13:07', path: '/nonexistent/2.jpg');
    await db.addFoodPhoto(
      day: yesterday,
      time: '19:42',
      path: '/nonexistent/3.jpg',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DietBlockPage(database: db),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FoodPhotosStrip), findsOneWidget);
    expect(find.text('Photos du jour'), findsOneWidget);
    expect(find.text('08:15'), findsOneWidget);
    expect(find.text('13:07'), findsOneWidget);

    // Ouvre le petit menu ⋯
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();

    expect(find.text('Prendre une photo'), findsOneWidget);
    expect(find.text('Choisir dans la galerie'), findsOneWidget);
    expect(find.text('Toutes les photos (3)'), findsOneWidget);

    // Ouvre la galerie complète rangée par jour
    await tester.tap(find.text('Toutes les photos (3)'));
    await tester.pumpAndSettle();

    expect(find.text('Photos alimentaires'), findsOneWidget);
    expect(
      find.text('Classées uniquement par jour · 3 photos au total'),
      findsOneWidget,
    );
    expect(find.text('2 photos'), findsOneWidget);
    expect(find.text('1 photo'), findsOneWidget);
  });

  testWidgets('FoodPhotosStrip affiche un etat vide propre sans photo',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DietBlockPage(database: db),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aucune photo ce jour'), findsOneWidget);
    expect(find.text('Touchez la caméra ou le menu ⋯'), findsOneWidget);
  });
}
