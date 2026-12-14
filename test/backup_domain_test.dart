import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:matapp/features/backup/domain/entities/backup_history_record.dart';

void main() {
  group('BackupDomain MVP v1.0 Tests', () {
    test('Valida cabecera mágica SQLite 3 correctamente', () {
      final validHeader = Uint8List.fromList(BackupDomain.sqlite3MagicHeader);
      final invalidHeader = Uint8List.fromList('NOT_A_SQLITE_DB!'.codeUnits);
      final tooShort = Uint8List.fromList([0x53, 0x51, 0x4C]);

      expect(BackupDomain.hasValidSqliteHeader(validHeader), isTrue);
      expect(BackupDomain.hasValidSqliteHeader(invalidHeader), isFalse);
      expect(BackupDomain.hasValidSqliteHeader(tooShort), isFalse);
    });

    test('Genera código de respaldo BKP-YYYYMMDD-## y formatea tamaños', () {
      expect(
        BackupDomain.generateBackupCode(DateTime(2026, 12, 8), 3),
        'BKP-20261208-03',
      );
      expect(BackupDomain.formatBytes(512), '512 B');
      expect(BackupDomain.formatBytes(2048), '2.0 KB');
      expect(BackupDomain.formatBytes(1048576), '1.00 MB');
    });
  });
}
