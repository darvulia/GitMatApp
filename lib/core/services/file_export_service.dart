import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final fileExportServiceProvider = Provider<FileExportService>((ref) {
  return const FileExportService();
});

/// Servicio local 100% offline para guardar archivos exportados (PDF, Excel, CSV, manifiestos).
class FileExportService {
  const FileExportService();

  Future<Directory> _ensureExportsDirectory() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final exportsDir = Directory(p.join(baseDir.path, 'exports'));
    if (!await exportsDir.exists()) {
      await exportsDir.create(recursive: true);
    }
    return exportsDir;
  }

  /// Guarda bytes binarios (p. ej. PDF o `.xlsx`) en almacenamiento local y devuelve el archivo creado.
  Future<File> saveBytes({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final dir = await _ensureExportsDirectory();
    final sanitized = fileName.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    final file = File(p.join(dir.path, sanitized));
    return file.writeAsBytes(bytes, flush: true);
  }

  /// Guarda contenido de texto (p. ej. CSV o manifiesto imprimible) en almacenamiento local.
  Future<File> saveText({
    required String fileName,
    required String content,
  }) async {
    final dir = await _ensureExportsDirectory();
    final sanitized = fileName.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    final file = File(p.join(dir.path, sanitized));
    return file.writeAsString(content, flush: true);
  }
}
