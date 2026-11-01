// Inspecte une base SQLite : schema, version, donnees.
// Usage : dart run tool/inspect_db.dart <chemin>
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

void main(List<String> args) {
  final db = sqlite3.open(args.first, mode: OpenMode.readOnly);

  void show(String label, String sql) {
    stdout.writeln('== $label');
    for (final r in db.select(sql)) {
      final cells = r.entries.map((e) => '${e.key}=${e.value}').join('  ');
      stdout.writeln('   $cells');
    }
  }

  show('version du schema', 'PRAGMA user_version');
  show(
    'tables',
    "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name",
  );
  show('colonnes de foods', 'PRAGMA table_info(foods)');
  show('colonnes de account', 'PRAGMA table_info(account)');
  show('compte des aliments', 'SELECT COUNT(*) AS n FROM foods');
  show(
    'compte des aliments nommes en francais',
    'SELECT COUNT(*) AS n FROM foods WHERE name_fr IS NOT NULL',
  );
  show('nombre de nuits', 'SELECT COUNT(*) AS n FROM sleep_entries');
  show('nombre de pesees', 'SELECT COUNT(*) AS n FROM weight_entries');
  show('objectif', 'SELECT * FROM weight_goal');
  show('compte', 'SELECT * FROM account');
  show(
    "exemples d'aliments",
    'SELECT id, name, name_fr FROM foods LIMIT 4',
  );
  db.dispose();
}
