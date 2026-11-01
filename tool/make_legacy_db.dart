// Fabrique une base de donnees au format d'une version anterieure de
// l'application (schema v3), avec des donnees plausibles.
// Usage : dart run tool/make_legacy_db.dart <chemin_de_sortie>
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

void main(List<String> args) {
  final out = args.isEmpty ? 'legacy.db' : args.first;
  final file = File(out);
  if (file.existsSync()) file.deleteSync();

  final db = sqlite3.open(out);

  // --- schema v3 ---------------------------------------------------------
  db.execute(
    'CREATE TABLE account (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'name TEXT NOT NULL DEFAULT "", dark_mode INTEGER NOT NULL DEFAULT 0)',
  );
  db.execute(
    'CREATE TABLE sleep_entries (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'day INTEGER NOT NULL UNIQUE, bedtime INTEGER NOT NULL, '
    'sleep_time INTEGER NOT NULL, wake_time INTEGER NOT NULL, '
    'feeling INTEGER NOT NULL DEFAULT 3)',
  );
  db.execute(
    'CREATE TABLE weight_entries (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'day INTEGER NOT NULL UNIQUE, weight_kg REAL NOT NULL)',
  );
  db.execute(
    'CREATE TABLE weight_goal (id INTEGER NOT NULL PRIMARY KEY, '
    'target_weight REAL NOT NULL, start_date INTEGER NOT NULL, '
    'starting_weight REAL NOT NULL)',
  );
  db.execute('PRAGMA user_version = 3;');

  int epoch(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;
  final today = DateTime.now();
  DateTime day(int offset) {
    final d = today.subtract(Duration(days: offset));
    return DateTime(d.year, d.month, d.day);
  }

  // --- donnees ------------------------------------------------------------
  db.execute("INSERT INTO account (id, name, dark_mode) VALUES (1, 'Nadia', 0)");

  // 40 nuits de sommeil, avec quelques trous.
  for (var i = 40; i >= 1; i--) {
    if (i % 7 == 3) continue; // semaine sans saisie
    final bedtime = 21 * 60 + (i % 4) * 15;
    db.execute(
      'INSERT INTO sleep_entries (day, bedtime, sleep_time, wake_time, feeling) '
      'VALUES (${epoch(day(i))}, $bedtime, ${bedtime + 20}, '
      '${6 * 60 + 30 + (i % 5) * 15}, ${3 + (i % 3)})',
    );
  }

  // 12 pesees reparties sur 3 mois.
  for (var i = 0; i < 12; i++) {
    db.execute(
      'INSERT INTO weight_entries (day, weight_kg) '
      'VALUES (${epoch(day(i * 9))}, ${85 - i * 0.25})',
    );
  }

  db.execute(
    'INSERT INTO weight_goal (id, target_weight, start_date, starting_weight) '
    'VALUES (1, 78, ${epoch(day(90))}, 85)',
  );

  db.dispose();
  stdout.writeln('Base v3 ecrite : $out');
}
