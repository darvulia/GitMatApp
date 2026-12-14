import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_database.dart';

/// Instancia única de la base de datos SQLite local (100% offline).
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});
