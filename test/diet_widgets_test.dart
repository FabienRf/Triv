import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:suivi/blocks/diet/diet_widgets.dart';
import 'package:suivi/core/theme/app_colors.dart';
import 'package:suivi/core/theme/app_theme.dart';

void main() {
  tearDown(() {
    themeDarkMode.value = false;
  });

  testWidgets('MacroMiniBars : les remplissages progressent réellement',
      (tester) async {
    themeDarkMode.value = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: SizedBox(
            width: 390,
            child: MacroMiniBars(
              kcal: 1759,
              goalKcal: 2000,
              protein: 85.2,
              goalProtein: 120,
              fat: 146,
              goalFat: 70,
              carbs: 47.2,
              goalCarbs: 250,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final boxes = tester
        .widgetList<FractionallySizedBox>(
          find.descendant(
            of: find.byType(MacroMiniBars),
            matching: find.byType(FractionallySizedBox),
          ),
        )
        .toList();

    expect(boxes.length, 4, reason: 'il doit y avoir 4 barres');
    final expected = [1759 / 2000, 85.2 / 120, 1.0, 47.2 / 250];
    for (var i = 0; i < 4; i++) {
      expect(
        boxes[i].widthFactor,
        closeTo(expected[i], 0.001),
        reason: 'widthFactor barre $i',
      );
      final size = tester.getSize(find.byType(FractionallySizedBox).at(i));
      expect(size.height, greaterThan(10), reason: 'remplissage non nul barre $i');
      expect(size.width, greaterThan(5), reason: 'remplissage visible barre $i');
    }
  });

  testWidgets('MacroMiniBars : la lettre reste sombre et sans fond, quel que soit le remplissage',
      (tester) async {
    // Même texte, trois remplissages très différents : vide, à moitié plein,
    // et au-delà de l'objectif. La lettre ne doit jamais changer de couleur.
    Future<List<Color>> read(double value) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SizedBox(
              width: 390,
              child: MacroMiniBars(
                kcal: value,
                goalKcal: 100,
                protein: value,
                goalProtein: 100,
                fat: value,
                goalFat: 100,
                carbs: value,
                goalCarbs: 100,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final letters = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(MacroMiniBars),
              matching: find.byType(Text),
            ),
          )
          .where((t) => (t.data ?? '').length == 1)
          .toList();
      expect(letters.length, 3, reason: 'lettres P / G / L');

      // Aucun fond, aucune pastille derrière la lettre.
      expect(
        find.descendant(
          of: find.byType(MacroMiniBars),
          matching: find.byType(Container),
        ),
        findsNothing,
        reason: 'la lettre ne doit pas avoir de fond',
      );

      return letters.map((t) => t.style?.color ?? AppColors.textPrimary).toList();
    }

    final empty = await read(0);
    final half = await read(50);
    final over = await read(200);

    expect(half, empty, reason: 'lettres identiques à 50 %');
    expect(over, empty, reason: 'lettres identiques au-delà de l\'objectif');
    for (final color in empty) {
      expect(color, AppColors.textPrimary, reason: 'toujours sombre');
    }
  });

  testWidgets(
    'MacroMiniBars : lettre et flamme toujours sombres, quel que soit le thème',
    (tester) async {
      Future<List<Color?>> read(double value, bool dark) async {
        themeDarkMode.value = dark;
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.dark : AppTheme.light,
            home: Scaffold(
              body: SizedBox(
                width: 390,
                child: MacroMiniBars(
                  kcal: value,
                  goalKcal: 100,
                  protein: value,
                  goalProtein: 100,
                  fat: value,
                  goalFat: 100,
                  carbs: value,
                  goalCarbs: 100,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final letters = tester
            .widgetList<Text>(
              find.descendant(
                of: find.byType(MacroMiniBars),
                matching: find.byType(Text),
              ),
            )
            .where((t) => (t.data ?? '').length == 1)
            .toList();
        expect(letters.length, 3, reason: 'lettres P / G / L');

        final icon = tester.widget<Icon>(
          find.descendant(
            of: find.byType(MacroMiniBars),
            matching: find.byType(Icon),
          ),
        );
        return [for (final t in letters) t.style?.color, icon.color];
      }

      for (final dark in [false, true]) {
        final empty = await read(0, dark);
        final half = await read(50, dark);
        final over = await read(200, dark);

        expect(half, empty, reason: 'identiques à 50 % (thème sombre : $dark)');
        expect(
          over,
          empty,
          reason: 'identiques au-delà de l\'objectif (thème sombre : $dark)',
        );
        for (final color in empty) {
          expect(
            color,
            AppColors.lightTextPrimary,
            reason: 'toujours sombre (thème sombre : $dark)',
          );
        }
      }
    },
  );

  testWidgets('MacroMiniBars : la lettre est dans la barre, sombre et sans fond',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SizedBox(
            width: 390,
            child: MacroMiniBars(
              kcal: 100,
              goalKcal: 100,
              protein: 100,
              goalProtein: 100,
              fat: 100,
              goalFat: 100,
              carbs: 100,
              goalCarbs: 100,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Aucun fond, aucune pastille derrière la lettre.
    expect(
      find.descendant(
        of: find.byType(MacroMiniBars),
        matching: find.byType(Container),
      ),
      findsNothing,
      reason: 'la lettre ne doit pas avoir de fond',
    );

    // La lettre est posée dans la barre : la première barre porte l'icône, les
    // trois suivantes portent chacune une lettre, à l'intérieur de leur barre.
    final bars = find.descendant(
      of: find.byType(MacroMiniBars),
      matching: find.byType(ClipRRect),
    );
    expect(tester.widgetList(bars).length, 4, reason: '4 barres');

    final letters = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(MacroMiniBars),
            matching: find.byType(Text),
          ),
        )
        .where((t) => (t.data ?? '').length == 1)
        .toList();
    expect(letters.length, 3, reason: 'lettres P / G / L');

    for (var i = 0; i < letters.length; i++) {
      final letter = tester.getRect(find.text(letters[i].data!));
      final bar = tester.getRect(bars.at(i + 1));
      expect(
        letter.left,
        greaterThanOrEqualTo(bar.left),
        reason: '${letters[i].data} dans sa barre',
      );
      expect(
        letter.right,
        lessThanOrEqualTo(bar.right),
        reason: '${letters[i].data} dans sa barre',
      );
      expect(
        letter.overlaps(bar),
        isTrue,
        reason: '${letters[i].data} doit être dans la barre',
      );
      expect(letters[i].style?.color, AppColors.lightTextPrimary);
    }
  });
}