import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:powergym_mobile/features/printer/data/models/printer_models.dart';

class PrinterPersistence {
  PrinterPersistence({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'power_gym_selected_printer';
  final FlutterSecureStorage _storage;

  Future<PrinterConfig?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return PrinterConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> write(PrinterConfig printer) =>
      _storage.write(key: _key, value: jsonEncode(printer.toJson()));

  Future<void> clear() => _storage.delete(key: _key);
}
