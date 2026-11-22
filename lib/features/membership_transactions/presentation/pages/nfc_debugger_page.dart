import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/core/nfc/nfc_reader.dart';

enum DebugLevel { success, warning, error }

class NfcDebugEntry {
  const NfcDebugEntry(this.level, this.title, this.detail);
  final DebugLevel level;
  final String title;
  final String detail;
}

class NfcDebuggerPage extends ConsumerStatefulWidget {
  const NfcDebuggerPage({super.key});
  @override
  ConsumerState<NfcDebuggerPage> createState() => _NfcDebuggerPageState();
}

class _NfcDebuggerPageState extends ConsumerState<NfcDebuggerPage> {
  final reader = NfcReader();
  final logs = <NfcDebugEntry>[];
  bool scanning = false;

  Future<void> scan() async {
    if (scanning) return;
    setState(() {
      scanning = true;
      logs.add(
        const NfcDebugEntry(
          DebugLevel.warning,
          'NFC',
          'Memulai pembacaan tag...',
        ),
      );
    });
    try {
      if (!await reader.isAvailable()) {
        throw StateError('NFC tidak tersedia atau belum diaktifkan.');
      }
      final result = await reader.scan();
      logs.add(NfcDebugEntry(DebugLevel.success, 'Raw UID', result.rawUid));
      logs.add(
        NfcDebugEntry(
          DebugLevel.success,
          'Normalized UID',
          result.normalizedUid,
        ),
      );
      logs.add(
        const NfcDebugEntry(
          DebugLevel.success,
          'Normalisasi',
          'Unsigned little-endian BigInt untuk UID hex colon-separated',
        ),
      );
      final response = await ref
          .read(apiClientProvider)
          .getDiagnostic(
            'rfid-cards/resolve',
            queryParameters: {'uuid_kartu': result.normalizedUid},
          );
      logs.add(
        NfcDebugEntry(
          response.isSuccess ? DebugLevel.success : DebugLevel.error,
          'API ${response.statusCode ?? '-'} (${response.duration.inMilliseconds} ms)',
          'GET /api/v1/${response.path}\nQuery: ${jsonEncode(response.queryParameters)}\nBody: ${jsonEncode(response.body)}${response.error == null ? '' : '\nError: ${response.error}'}',
        ),
      );
    } catch (error) {
      logs.add(NfcDebugEntry(DebugLevel.error, 'Gagal', '$error'));
    } finally {
      if (mounted) setState(() => scanning = false);
    }
  }

  Future<void> copyLogs() async {
    await Clipboard.setData(
      ClipboardData(
        text: logs
            .map((e) => '[${e.level.name}] ${e.title}\n${e.detail}')
            .join('\n\n'),
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Log disalin.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: scanning ? null : scan,
              icon: const Icon(Icons.nfc),
              label: Text(scanning ? 'Scanning...' : 'Scan NFC'),
            ),
            OutlinedButton.icon(
              onPressed: logs.isEmpty ? null : copyLogs,
              icon: const Icon(Icons.copy),
              label: const Text('Salin Log'),
            ),
            TextButton.icon(
              onPressed: logs.isEmpty ? null : () => setState(logs.clear),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Hapus'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (logs.isEmpty)
          const Text('Belum ada log. Tempelkan kartu lalu tekan Scan NFC.'),
        for (final entry in logs) _entry(entry),
      ],
    ),
  );

  Widget _entry(NfcDebugEntry entry) {
    final color = switch (entry.level) {
      DebugLevel.success => Colors.green,
      DebugLevel.warning => Colors.orange,
      DebugLevel.error => Colors.red,
    };
    return Card(
      child: ListTile(
        leading: Icon(
          entry.level == DebugLevel.success
              ? Icons.check_circle
              : entry.level == DebugLevel.warning
              ? Icons.warning
              : Icons.error,
          color: color,
        ),
        title: Text(entry.title),
        subtitle: SelectableText(entry.detail),
      ),
    );
  }
}
