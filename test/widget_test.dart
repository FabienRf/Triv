import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:suivi/core/theme/app_theme.dart';
import 'package:suivi/data/database/app_database.dart';
import 'package:suivi/screens/home_page.dart';
import 'package:suivi/screens/settings_page.dart';
import 'package:suivi/screens/splash_screen.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  testWidgets('splash affiche Bonjour et le prénom', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SplashScreen(name: 'Nadia')),
    );

    expect(find.text('Bonjour'), findsOneWidget);
    expect(find.text('Nadia'), findsOneWidget);
  });

  testWidgets('home salue l’utilisateur et liste les blocs réels', (
    tester,
  ) async {
    await database.setAccountName('Nadia');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomePage(database: database),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bonjour,'), findsOneWidget);
    expect(find.text('Nadia'), findsOneWidget);
    expect(tileOf('menuTileSleep', 'Sommeil'), findsOneWidget);
    expect(tileOf('menuTileWeight', 'Poids'), findsOneWidget);
    expect(tileOf('menuTileNutrition', 'Nutrition'), findsOneWidget);
  });

  testWidgets('navigation : bloc Sommeil et paramètres', (tester) async {
    await database.setAccountName('Nadia');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomePage(database: database),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Sommeil'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Aucune donnée'), findsNWidgets(4));
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Menu'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text('Exporter une sauvegarde'), findsOneWidget);
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('bloc poids : ajouter un objectif à défaut de données', (
    tester,
  ) async {
    await database.setAccountName('Nadia');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomePage(database: database),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Poids'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Poids actuel'), findsOneWidget);
    expect(
      find.text(
        'Utilisez le bouton « + » pour ajouter une pesée.\n'
        'L’évolution apparaîtra ici.',
      ),
      findsOneWidget,
    );
    expect(find.text('Ajouter un objectif'), findsOneWidget);
  });
}

/// Titre d'une tuile du Menu : la barre basse porte le même libellé, on cible
/// la tuile par sa clé.
Finder tileOf(String tileKey, String title) => find.descendant(
  of: find.byKey(Key(tileKey)),
  matching: find.text(title),
);
