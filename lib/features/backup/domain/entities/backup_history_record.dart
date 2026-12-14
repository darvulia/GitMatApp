import 'dart:typed_data';

/// Estado del respaldo manual (`backup_history.status` MVP v1.0).
enum BackupRecordStatus {
  success('SUCCESS', 'Íntegro'),
  failed('FAILED', 'Error');

  final String code;
  final String displayName;

  const BackupRecordStatus(this.code, this.displayName);

  static BackupRecordStatus fromCode(String? code) {
    return code == 'FAILED'
        ? BackupRecordStatus.failed
        : BackupRecordStatus.success;
  }
}

/// Registro del historial de respaldos locales (`backup_history` MVP v1.0).
class BackupHistoryRecord {
  final String id;
  final String code; // BKP-YYYYMMDD-##
  final String fileName;
  final String filePath;
  final DateTime createdAt;
  final int fileSizeBytes;
  final BackupRecordStatus status;
  final String notes;

  const BackupHistoryRecord({
    required this.id,
    required this.code,
    required this.fileName,
    required this.filePath,
    required this.createdAt,
    required this.fileSizeBytes,
    required this.status,
    this.notes = 'Incluye: Compras, Catálogos, Cortes y Caja',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'file_name': fileName,
        'file_path': filePath,
        'created_at': createdAt.toIso8601String(),
        'file_size_bytes': fileSizeBytes,
        'status': status.code,
        'notes': notes,
      };

  factory BackupHistoryRecord.fromJson(Map<String, dynamic> json) {
    return BackupHistoryRecord(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? 'BKP-20261208-01',
      fileName: json['file_name'] as String? ?? 'matapp_backup.sqlite',
      filePath: json['file_path'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt() ?? 0,
      status: BackupRecordStatus.fromCode(json['status'] as String?),
      notes: json['notes'] as String? ??
          'Incluye: Compras, Catálogos, Cortes y Caja',
    );
  }
}

/// Reglas y utilidades puras para respaldo/restauración manual SQLite (`manual` MVP v1.0).
class BackupDomain {
  const BackupDomain._();

  /// Encabezado mágico oficial de SQLite 3 (`"SQLite format 3\0"`).
  static const List<int> sqlite3MagicHeader = [
    0x53, 0x51, 0x4C, 0x69, 0x74, 0x65, 0x20, 0x66,
    0x6F, 0x72, 0x6D, 0x61, 0x74, 0x20, 0x33, 0x00,
  ];

  /// Verifica que los primeros 16 bytes correspondan a una base SQLite 3 válida.
  static bool hasValidSqliteHeader(Uint8List bytes) {
    if (bytes.length < sqlite3MagicHeader.length) return false;
    for (int i = 0; i < sqlite3MagicHeader.length; i++) {
      if (bytes[i] != sqlite3MagicHeader[i]) return false;
    }
    return true;
  }

  /// Genera código legible `BKP-YYYYMMDD-##`.
  static String generateBackupCode(DateTime date, int sequenceNumber) {
    final yyyy = date.year.toString().padLeft(4, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    final seq = sequenceNumber.toString().padLeft(2, '0');
    return 'BKP-$yyyy$mm$dd-$seq';
  }

  /// Formatea el tamaño del archivo de forma legible (`B`, `KB`, `MB`).
  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024.0;
    if (kb < 1024.0) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024.0;
    return '${mb.toStringAsFixed(2)} MB';
  }
}
