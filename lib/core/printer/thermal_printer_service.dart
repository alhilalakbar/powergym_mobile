import 'package:flutter_esc_pos_bluetooth_universal/flutter_esc_pos_bluetooth_universal.dart';
import 'package:powergym_mobile/features/printer/data/models/printer_models.dart';

class ThermalPrinterService {
  ThermalPrinterService._();
  static final instance = ThermalPrinterService._();
  final manager = PrinterBluetoothManager(
    license: License.nonprofit,
    paperSize: ThermalPosPrinterPageSize.size58mm,
  );
  bool _printing = false;
  bool _manualDisconnect = false;
  Future<void>? _connecting;
  Stream<BluetoothConnectionStatus> get status => manager.connectionStatus;
  BluetoothConnectionStatus get currentStatus => manager.status;
  Stream<List<BluetoothPrinter>> get scanResults => manager.scanResults;
  Future<bool> requestPermissions() => manager.requestPermissions();
  Future<BluetoothAvailability> checkAvailability() =>
      manager.checkAvailability();
  bool get isConnected => manager.isConnected;
  bool get manualDisconnect => _manualDisconnect;
  Future<void> scan() =>
      manager.startScan(types: {BluetoothPrinterType.classic});
  Future<void> stopScan() => manager.stopScan();
  Future<void> connect(PrinterConfig config) async {
    _manualDisconnect = false;
    if (manager.isConnected) return;
    final existing = _connecting;
    if (existing != null) return existing;
    final operation = _connect(config);
    _connecting = operation;
    try {
      await operation;
    } finally {
      if (identical(_connecting, operation)) _connecting = null;
    }
  }

  Future<void> _connect(PrinterConfig config) async {
    await manager.selectPrinter(
      BluetoothPrinter(
        name: config.name,
        id: config.address,
        type: BluetoothPrinterType.classic,
      ),
    );
    final result = await manager.connect();
    if (!result.isSuccess) throw StateError(result.msg);
  }

  Future<void> ensureConnected(PrinterConfig config) {
    if (_manualDisconnect) {
      throw StateError(
        'Printer diputuskan secara manual. Hubungkan kembali terlebih dahulu.',
      );
    }
    return connect(config);
  }

  Future<void> disconnect({bool manual = true}) async {
    if (manual) _manualDisconnect = true;
    await manager.disconnect();
  }

  void allowReconnect() => _manualDisconnect = false;
  Future<void> printBytes(List<int> bytes) async {
    if (_printing) throw StateError('Pencetakan sedang berlangsung.');
    _printing = true;
    try {
      final result = await manager.printTicket(bytes);
      if (!result.isSuccess) throw StateError(result.msg);
    } finally {
      _printing = false;
    }
  }
}
