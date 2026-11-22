import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_esc_pos_bluetooth_universal/flutter_esc_pos_bluetooth_universal.dart';
import 'package:powergym_mobile/features/printer/data/models/printer_models.dart';
import 'package:powergym_mobile/core/printer/thermal_printer_service.dart';

final thermalPrinterServiceProvider = Provider((ref) => ThermalPrinterService.instance);
final printerProvider = NotifierProvider<PrinterController, PrinterState>(PrinterController.new);

class PrinterState {
  const PrinterState({this.devices = const [], this.selected, this.status = BluetoothConnectionStatus.disconnected, this.scanning = false, this.busy = false, this.error});
  final List<BluetoothDeviceModel> devices;
  final PrinterConfig? selected;
  final BluetoothConnectionStatus status;
  final bool scanning, busy;
  final Object? error;
  PrinterState copyWith({List<BluetoothDeviceModel>? devices, PrinterConfig? selected, BluetoothConnectionStatus? status, bool? scanning, bool? busy, Object? error = _unset}) => PrinterState(devices: devices ?? this.devices, selected: selected ?? this.selected, status: status ?? this.status, scanning: scanning ?? this.scanning, busy: busy ?? this.busy, error: identical(error, _unset) ? this.error : error);
}
const _unset = Object();

class PrinterController extends Notifier<PrinterState> {
  StreamSubscription? _scan;
  StreamSubscription? _status;
  @override PrinterState build() {
    final service = ref.read(thermalPrinterServiceProvider);
    _status = service.status.listen((value) { if (ref.mounted) state = state.copyWith(status: value); });
    ref.onDispose(() { _scan?.cancel(); _status?.cancel(); });
    return PrinterState(status: service.currentStatus);
  }
  Future<void> discover() async {
    if (state.scanning) return;
    state = state.copyWith(scanning: true, error: null);
    try {
      final service = ref.read(thermalPrinterServiceProvider);
      if (!await service.requestPermissions()) throw StateError('Izin Bluetooth ditolak.');
      _scan?.cancel();
      _scan = service.scanResults.listen((devices) { if (ref.mounted) state = state.copyWith(devices: devices.map((d) => BluetoothDeviceModel(name: d.displayName, address: d.id, isPaired: d.isPaired)).toList()); });
      await service.scan();
    } catch (e) { if (ref.mounted) state = state.copyWith(error: e); }
    finally { if (ref.mounted) state = state.copyWith(scanning: false); }
  }
  void select(BluetoothDeviceModel device) => state = state.copyWith(selected: PrinterConfig.fromDevice(device));
  Future<void> connect() async { final selected = state.selected; if (selected == null) return; state = state.copyWith(busy: true, error: null); try { await ref.read(thermalPrinterServiceProvider).connect(selected); } catch (e) { if (ref.mounted) state = state.copyWith(error: e); } finally { if (ref.mounted) state = state.copyWith(busy: false); } }
  Future<void> disconnect() async { try { await ref.read(thermalPrinterServiceProvider).disconnect(); } catch (e) { if (ref.mounted) state = state.copyWith(error: e); } }
  Future<void> testPrint() async { if (state.selected == null) return; state = state.copyWith(busy: true, error: null); try { final service = ref.read(thermalPrinterServiceProvider); await service.connect(state.selected!); await service.printBytes([0x1B, 0x61, 0x01, ...'POWER GYM\nTEST PRINT\n'.codeUnits, 0x1B, 0x61, 0x00, 0x0A, 0x0A, 0x0A]); await service.disconnect(); } catch (e) { if (ref.mounted) state = state.copyWith(error: e); } finally { if (ref.mounted) state = state.copyWith(busy: false); } }
}
