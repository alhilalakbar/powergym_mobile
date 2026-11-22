import 'package:flutter_esc_pos_bluetooth_universal/flutter_esc_pos_bluetooth_universal.dart';
import 'package:powergym_mobile/features/printer/data/models/printer_models.dart';

class ThermalPrinterService {
  ThermalPrinterService._();
  static final instance = ThermalPrinterService._();
  final manager = PrinterBluetoothManager(license: License.nonprofit, paperSize: ThermalPosPrinterPageSize.size58mm);
  bool _printing = false;
  Stream<BluetoothConnectionStatus> get status => manager.connectionStatus;
  BluetoothConnectionStatus get currentStatus => manager.status;
  Stream<List<BluetoothPrinter>> get scanResults => manager.scanResults;
  Future<bool> requestPermissions() => manager.requestPermissions();
  Future<void> scan() => manager.startScan(types: {BluetoothPrinterType.classic});
  Future<void> stopScan() => manager.stopScan();
  Future<void> connect(PrinterConfig config) async { await manager.selectPrinter(BluetoothPrinter(name: config.name, id: config.address, type: BluetoothPrinterType.classic)); final result = await manager.connect(); if (!result.isSuccess) throw StateError(result.msg); }
  Future<void> disconnect() => manager.disconnect();
  Future<void> printBytes(List<int> bytes) async { if (_printing) throw StateError('Pencetakan sedang berlangsung.'); _printing = true; try { final result = await manager.printTicket(bytes); if (!result.isSuccess) throw StateError(result.msg); } finally { _printing = false; } }
}
