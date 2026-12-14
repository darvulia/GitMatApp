import 'dart:math';

/// Generador y validador 100% offline de identificadores UUID v4 (RFC 4122).
class UuidGenerator {
  UuidGenerator._();

  static final Random _random = Random.secure();
  static final RegExp _uuidV4Regex = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  /// Genera un nuevo UUID v4 criptográficamente aleatorio en minúsculas.
  static String v4() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    // RFC 4122 §4.4: versión 4 y variante 10xx
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }

  /// Verifica si [value] tiene formato válido UUID v4.
  static bool isValid(String? value) {
    if (value == null || value.isEmpty) return false;
    return _uuidV4Regex.hasMatch(value);
  }
}
