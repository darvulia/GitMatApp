import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';
import '../../domain/entities/backup_history_record.dart';

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return BackupRepository(ref.watch(databaseProvider));
});

/// Repositorio del historial de respaldos locales (`backup_history`).
class BackupRepository {
  final AppDatabase db;

  BackupRepository(this.db);

  Future<List<BackupHistoryRecord>> getBackupHistory() async {
    final rows = await (db.select(db.backupHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return rows
        .map(
          (r) => BackupHistoryRecord(
            id: r.id,
            code: r.code,
            fileName: r.fileName,
            filePath: r.filePath,
            createdAt: DateTime.tryParse(r.createdAt) ?? DateTime.now(),
            fileSizeBytes: r.fileSizeBytes ?? 0,
            status: BackupRecordStatus.fromCode(r.status),
            notes: r.notes ?? '',
          ),
        )
        .toList();
  }

  Future<void> insertBackupHistory(BackupHistoryRecord record) async {
    await db.into(db.backupHistory).insertOnConflictUpdate(
          BackupHistoryCompanion.insert(
            id: record.id,
            code: record.code,
            fileName: record.fileName,
            filePath: record.filePath,
            createdAt: record.createdAt.toIso8601String(),
            fileSizeBytes: Value(record.fileSizeBytes),
            status: record.status.code,
            notes: Value(record.notes),
          ),
        );
  }

  Future<void> deleteBackupHistory(String id) async {
    await (db.delete(db.backupHistory)..where((t) => t.id.equals(id))).go();
  }
}
