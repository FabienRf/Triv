import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'data/database/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  unawaited(database.ensureFoodSeed());
  runApp(SuiviApp(database: database));
}