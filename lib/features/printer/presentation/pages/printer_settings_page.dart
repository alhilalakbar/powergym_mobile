import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/printer/presentation/viewmodels/printer_providers.dart';

class PrinterSettingsPage extends ConsumerWidget {
  const PrinterSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(printerProvider);
    final controller = ref.read(printerProvider.notifier);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Pilih Printer Thermal yang ingin dihubungkan',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: state.scanning ? null : controller.discover,
            icon: const Icon(Icons.bluetooth_searching),
            label: Text(state.scanning ? 'Mencari...' : 'Cari Printer'),
          ),
          const SizedBox(height: AppSpacing.md),
          if (state.devices.isEmpty) const Text('Belum ada printer ditemukan.'),
          for (final device in state.devices)
            Card(
              child: ListTile(
                title: Text(device.name),
                subtitle: Text(device.address),
                selected: state.selected?.address == device.address,
                onTap: () => controller.select(device),
              ),
            ),
          if (state.selected != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Terpilih: ${state.selected!.name}'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton(
                  onPressed: state.busy || state.reconnecting
                      ? null
                      : controller.connect,
                  child: const Text('Hubungkan'),
                ),
                OutlinedButton(
                  onPressed: state.busy || state.reconnecting
                      ? null
                      : controller.disconnect,
                  child: const Text('Putuskan'),
                ),
                OutlinedButton(
                  onPressed: state.busy || state.reconnecting
                      ? null
                      : controller.testPrint,
                  child: const Text('Test Print'),
                ),
              ],
            ),
          ],
          if (state.reconnecting)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.md),
              child: Text('Menghubungkan kembali...'),
            ),
          if (state.bluetoothUnavailable)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.md),
              child: Text('Bluetooth tidak tersedia.'),
            ),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text('Printer gagal: ${state.error}'),
            ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Text('Status koneksi: ${state.status.name}'),
          ),
        ],
      ),
    );
  }
}
