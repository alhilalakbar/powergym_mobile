import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/member_checkin/data/models/member_checkin_models.dart';
import 'package:powergym_mobile/core/nfc/nfc_reader.dart';
import 'package:powergym_mobile/features/member_checkin/presentation/viewmodels/member_checkin_providers.dart';

class MemberCheckinHistoryPage extends ConsumerStatefulWidget {
  const MemberCheckinHistoryPage({super.key});
  @override
  ConsumerState<MemberCheckinHistoryPage> createState() =>
      _MemberCheckinHistoryPageState();
}

class _MemberCheckinHistoryPageState
    extends ConsumerState<MemberCheckinHistoryPage> {
  int page = 1;
  String uid = '';
  String? dateFrom;
  String? dateTo;
  final nfcReader = NfcReader();
  bool scanning = false;
  Object? scanError;
  int scanAttempt = 0;

  @override
  void dispose() {
    scanAttempt++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = MemberCheckinHistoryQuery(
      page: page,
      uid: uid.isEmpty ? null : uid,
      dateFrom: dateFrom,
      dateTo: dateTo,
    );
    final state = ref.watch(memberCheckinHistoryProvider(query));
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          TextField(
            enabled: !scanning,
            decoration: const InputDecoration(
              labelText: 'Cari UID kartu',
              prefixIcon: Icon(Icons.search),
            ),
            onSubmitted: (value) => setState(() {
              uid = value.trim();
              page = 1;
            }),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: scanning ? null : _scanForHistory,
            icon: scanning
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.nfc_outlined),
            label: Text(scanning ? 'Menunggu kartu...' : 'Scan Kartu RFID'),
          ),
          Text(
            uid.isEmpty
                ? 'Ketik UID lalu tekan Enter, atau scan kartu untuk mencari riwayat.'
                : 'Filter UID: $uid',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (scanError != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _message(scanError!),
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: scanning ? null : _scanForHistory,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(true),
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    dateFrom == null
                        ? 'Tanggal mulai'
                        : formatMobileDate(dateFrom),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(false),
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    dateTo == null ? 'Tanggal akhir' : formatMobileDate(dateTo),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          state.when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: _message(error),
              onRetry: () =>
                  ref.invalidate(memberCheckinHistoryProvider(query)),
            ),
            data: (result) => _History(
              result: result,
              page: page,
              onPage: (value) => setState(() => page = value),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _scanForHistory() async {
    if (scanning) return;
    final attempt = ++scanAttempt;
    setState(() {
      scanning = true;
      scanError = null;
    });
    try {
      if (!await nfcReader.isAvailable()) {
        throw StateError('NFC tidak tersedia atau belum diaktifkan.');
      }
      final result = await nfcReader.scan();
      if (!mounted || attempt != scanAttempt) return;
      setState(() {
        uid = result.normalizedUid;
        page = 1;
      });
    } catch (error) {
      if (mounted && attempt == scanAttempt) setState(() => scanError = error);
    } finally {
      if (mounted && attempt == scanAttempt) setState(() => scanning = false);
    }
  }

  Future<void> _pickDate(bool from) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
    );
    if (picked == null) return;
    final value =
        '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    setState(() {
      if (from)
        dateFrom = value;
      else
        dateTo = value;
      page = 1;
    });
  }
}

class _History extends StatelessWidget {
  const _History({
    required this.result,
    required this.page,
    required this.onPage,
  });
  final MemberCheckinHistoryResult result;
  final int page;
  final ValueChanged<int> onPage;
  @override
  Widget build(BuildContext context) => result.items.isEmpty
      ? const EmptyState(message: 'Belum ada riwayat check-in.')
      : Column(
          children: [
            for (final item in result.items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.code,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text('Member: ${item.memberName ?? '#${item.memberId}'}'),
                      Text('UID: ${item.uid ?? '-'}'),
                      Text('Operator: ${item.operatorName ?? '-'}'),
                      Text('Waktu: ${formatMobileDate(item.checkedInAt)}'),
                    ],
                  ),
                ),
              ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  'Halaman ${result.meta.currentPage} dari ${result.meta.lastPage}',
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: page > 1 ? () => onPage(page - 1) : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      onPressed: page < result.meta.lastPage
                          ? () => onPage(page + 1)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
}

String _message(Object error) =>
    error is AppException ? error.userMessage : 'Riwayat tidak dapat dimuat.';
