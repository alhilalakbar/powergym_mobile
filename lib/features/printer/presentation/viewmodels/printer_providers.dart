import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_esc_pos_bluetooth_universal/flutter_esc_pos_bluetooth_universal.dart';
import 'package:powergym_mobile/features/printer/data/models/printer_models.dart';
import 'package:powergym_mobile/core/printer/thermal_printer_service.dart';
import 'package:powergym_mobile/core/printer/printer_persistence.dart';

final thermalPrinterServiceProvider = Provider(
  (ref) => ThermalPrinterService.instance,
);
final printerPersistenceProvider = Provider((ref) => PrinterPersistence());
final printerProvider = NotifierProvider<PrinterController, PrinterState>(
  PrinterController.new,
);

class PrinterState {
  const PrinterState({
    this.devices = const [],
    this.selected,
    this.status = BluetoothConnectionStatus.disconnected,
    this.scanning = false,
    this.busy = false,
    this.reconnecting = false,
    this.bluetoothUnavailable = false,
    this.error,
  });
  final List<BluetoothDeviceModel> devices;
  final PrinterConfig? selected;
  final BluetoothConnectionStatus status;
  final bool scanning, busy;
  final bool reconnecting, bluetoothUnavailable;
  final Object? error;
  PrinterState copyWith({
    List<BluetoothDeviceModel>? devices,
    PrinterConfig? selected,
    BluetoothConnectionStatus? status,
    bool? scanning,
    bool? busy,
    bool? reconnecting,
    bool? bluetoothUnavailable,
    Object? error = _unset,
  }) => PrinterState(
    devices: devices ?? this.devices,
    selected: selected ?? this.selected,
    status: status ?? this.status,
    scanning: scanning ?? this.scanning,
    busy: busy ?? this.busy,
    reconnecting: reconnecting ?? this.reconnecting,
    bluetoothUnavailable: bluetoothUnavailable ?? this.bluetoothUnavailable,
    error: identical(error, _unset) ? this.error : error,
  );
}

const _unset = Object();

class PrinterController extends Notifier<PrinterState> {
  StreamSubscription? _scan;
  StreamSubscription? _status;
  Future<void>? _reconnect;
  Timer? _retryTimer;
  int _retryAttempt = 0;
  @override
  PrinterState build() {
    final service = ref.read(thermalPrinterServiceProvider);
    _status = service.status.listen((value) {
      if (!ref.mounted) return;
      state = state.copyWith(status: value);
      if (value == BluetoothConnectionStatus.connected) {
        _retryAttempt = 0;
        _retryTimer?.cancel();
      } else if (value == BluetoothConnectionStatus.disconnected) {
        _scheduleBoundedRetry();
      }
    });
    ref.onDispose(() {
      _scan?.cancel();
      _status?.cancel();
      _retryTimer?.cancel();
    });
    return PrinterState(status: service.currentStatus);
  }

  Future<void> discover() async {
    if (state.scanning) return;
    state = state.copyWith(scanning: true, error: null);
    try {
      final service = ref.read(thermalPrinterServiceProvider);
      if (!await service.requestPermissions()) {
        throw StateError('Izin Bluetooth ditolak.');
      }
      _scan?.cancel();
      _scan = service.scanResults.listen((devices) {
        if (ref.mounted) {
          state = state.copyWith(
            devices: devices
                .map(
                  (d) => BluetoothDeviceModel(
                    name: d.displayName,
                    address: d.id,
                    isPaired: d.isPaired,
                  ),
                )
                .toList(),
          );
        }
      });
      await service.scan();
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e);
    } finally {
      if (ref.mounted) state = state.copyWith(scanning: false);
    }
  }

  void select(BluetoothDeviceModel device) =>
      state = state.copyWith(selected: PrinterConfig.fromDevice(device));
  Future<void> initialize() async {
    final stored = await ref.read(printerPersistenceProvider).read();
    if (!ref.mounted || stored == null) return;
    state = state.copyWith(selected: stored);
    await reconnect();
  }

  Future<void> reconnect() async {
    final existing = _reconnect;
    if (existing != null) {
      await existing;
      return;
    }
    if (state.selected == null) return;
    final operation = _reconnectPrinter(state.selected!);
    _reconnect = operation;
    try {
      await operation;
    } finally {
      if (identical(_reconnect, operation)) _reconnect = null;
    }
  }

  Future<void> _reconnectPrinter(PrinterConfig selected) async {
    final service = ref.read(thermalPrinterServiceProvider);
    if (service.manualDisconnect) return;
    state = state.copyWith(reconnecting: true, error: null);
    try {
      if (!await service.requestPermissions()) {
        throw StateError('Izin Bluetooth ditolak.');
      }
      final availability = await service.checkAvailability();
      if (availability != BluetoothAvailability.available) {
        if (ref.mounted) state = state.copyWith(bluetoothUnavailable: true);
        return;
      }
      await service.connect(selected);
      if (ref.mounted) state = state.copyWith(bluetoothUnavailable: false);
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e);
    } finally {
      if (ref.mounted) state = state.copyWith(reconnecting: false);
    }
  }

  Future<void> onResumed() => reconnect();

  void _scheduleBoundedRetry() {
    if (_retryTimer != null || state.selected == null) return;
    final service = ref.read(thermalPrinterServiceProvider);
    if (service.manualDisconnect || _retryAttempt >= 3) return;
    _retryAttempt++;
    final delay = Duration(seconds: 2 << (_retryAttempt - 1));
    _retryTimer = Timer(delay, () {
      _retryTimer = null;
      unawaited(reconnect());
    });
  }

  Future<void> connect() async {
    final selected = state.selected;
    if (selected == null) return;
    state = state.copyWith(busy: true, error: null);
    try {
      final service = ref.read(thermalPrinterServiceProvider);
      service.allowReconnect();
      await service.connect(selected);
      await ref.read(printerPersistenceProvider).write(selected);
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e);
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }

  Future<void> disconnect() async {
    try {
      await ref.read(thermalPrinterServiceProvider).disconnect();
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e);
    }
  }

  Future<void> testPrint() async {
    if (state.selected == null) return;
    state = state.copyWith(busy: true, error: null);
    try {
      final selected = state.selected!;
      final service = ref.read(thermalPrinterServiceProvider);
      service.allowReconnect();
      await service.connect(selected);
      await ref.read(printerPersistenceProvider).write(selected);
      await service.printBytes([
        0x1B,
        0x61,
        0x01,
        ...'POWER GYM\nTEST PRINT\nTesting Doang\nManchester United Till Die'.codeUnits,
        0x1B,
        0x61,
        0x00,
        0x0A,
        0x0A,
        0x0A,
      ]);
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e);
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }
}
