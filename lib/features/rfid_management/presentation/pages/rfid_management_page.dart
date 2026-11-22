import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/status_badge.dart';
import 'package:powergym_mobile/features/members/data/models/member_models.dart';
import 'package:powergym_mobile/features/members/presentation/viewmodels/member_providers.dart';
import 'package:powergym_mobile/core/nfc/nfc_reader.dart';
import 'package:powergym_mobile/features/rfid_management/data/models/rfid_management_models.dart';
import 'package:powergym_mobile/features/rfid_management/presentation/viewmodels/rfid_management_providers.dart';

class RfidManagementPage extends ConsumerStatefulWidget {
  const RfidManagementPage({super.key});
  @override
  ConsumerState<RfidManagementPage> createState() => _RfidManagementPageState();
}

class _RfidManagementPageState extends ConsumerState<RfidManagementPage> {
  MemberModel? member;
  int page = 1;
  final nfcReader = NfcReader();
  String? rawUid;
  String? normalizedUid;
  Object? scanError;
  bool scanning = false;
  int scanAttempt = 0;

  @override
  void dispose() {
    scanAttempt++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cards = member == null
        ? null
        : ref.watch(
            rfidCardsProvider(RfidCardsQuery(memberId: member!.id, page: page)),
          );
    final mutation = ref.watch(rfidMutationProvider);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text(
            'Daftarkan kartu baru atau ganti kartu aktif. Kartu lama tetap tersimpan sebagai riwayat.',
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: mutation.busy || scanning ? null : _chooseMember,
                  icon: const Icon(Icons.person_search_outlined),
                  label: Text(
                    member == null
                        ? 'Pilih member'
                        : '${member!.name} (${member!.code})',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: member == null || mutation.busy || scanning
                      ? null
                      : _scanCard,
                  icon: scanning
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.nfc_outlined),
                  label: Text(
                    scanning ? 'Menunggu kartu...' : 'Scan Kartu RFID',
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  scanning
                      ? 'Tempelkan kartu RFID ke belakang ponsel.'
                      : normalizedUid == null
                      ? 'Pilih member lalu scan kartu untuk membaca UID.'
                      : 'Kartu berhasil dibaca dan siap disimpan.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (scanError != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _message(scanError!),
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                if (normalizedUid != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'UID hasil pemindaian',
                      prefixIcon: Icon(Icons.check_circle_outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          normalizedUid!,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (rawUid != null)
                          Text(
                            'Raw UID: $rawUid',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                FilledButton.icon(
                  onPressed:
                      member == null ||
                          normalizedUid == null ||
                          mutation.busy ||
                          scanning
                      ? null
                      : _save,
                  icon: mutation.busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: const Text('Simpan / Ganti kartu'),
                ),
                if (mutation.error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _message(mutation.error!),
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                if (mutation.success != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    mutation.success!,
                    style: const TextStyle(color: Colors.green),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (cards == null)
            const EmptyState(message: 'Pilih member untuk melihat kartu RFID.')
          else
            cards.when(
              loading: () => const LoadingState(),
              error: (error, _) => ErrorState(
                message: _message(error),
                onRetry: () => ref.invalidate(
                  rfidCardsProvider(
                    RfidCardsQuery(memberId: member!.id, page: page),
                  ),
                ),
              ),
              data: (result) => _Cards(
                result: result,
                page: page,
                onPage: (value) => setState(() => page = value),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _chooseMember() async {
    final selected = await showModalBottomSheet<MemberModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _MemberPicker(),
    );
    if (selected != null) {
      setState(() {
        member = selected;
        page = 1;
        rawUid = null;
        normalizedUid = null;
        scanError = null;
      });
    }
  }

  Future<void> _scanCard() async {
    if (scanning || member == null) return;
    final attempt = ++scanAttempt;
    setState(() {
      scanning = true;
      rawUid = null;
      normalizedUid = null;
      scanError = null;
    });
    try {
      if (!await nfcReader.isAvailable()) {
        throw StateError('NFC tidak tersedia atau belum diaktifkan.');
      }
      final result = await nfcReader.scan();
      if (!mounted || attempt != scanAttempt) return;
      setState(() {
        rawUid = result.rawUid;
        normalizedUid = result.normalizedUid;
      });
    } catch (error) {
      if (!mounted || attempt != scanAttempt) return;
      setState(() => scanError = error);
    } finally {
      if (mounted && attempt == scanAttempt) {
        setState(() => scanning = false);
      }
    }
  }

  Future<void> _save() async {
    await ref
        .read(rfidMutationProvider.notifier)
        .save(memberId: member!.id, uid: normalizedUid!);
    if (mounted && ref.read(rfidMutationProvider).success != null) {
      setState(() {
        rawUid = null;
        normalizedUid = null;
        scanError = null;
      });
    }
  }
}

class _MemberPicker extends ConsumerStatefulWidget {
  const _MemberPicker();
  @override
  ConsumerState<_MemberPicker> createState() => _MemberPickerState();
}

class _MemberPickerState extends ConsumerState<_MemberPicker> {
  String search = '';
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(
      memberListProvider(MemberListQuery(search: search)),
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .7,
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Cari member',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => search = value),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: state.when(
                  loading: () => const LoadingState(),
                  error: (error, _) => ErrorState(message: _message(error)),
                  data: (result) => result.items.isEmpty
                      ? const EmptyState(message: 'Member tidak ditemukan.')
                      : ListView(
                          children: [
                            for (final item in result.items)
                              ListTile(
                                title: Text(item.name),
                                subtitle: Text(item.code),
                                onTap: () => Navigator.pop(context, item),
                              ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards({
    required this.result,
    required this.page,
    required this.onPage,
  });
  final RfidCardListResult result;
  final int page;
  final ValueChanged<int> onPage;
  @override
  Widget build(BuildContext context) => result.items.isEmpty
      ? const EmptyState(message: 'Member belum memiliki kartu RFID.')
      : Column(
          children: [
            for (final item in result.items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.uid,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          StatusBadge(label: item.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text('Diterbitkan: ${formatMobileDate(item.issuedAt)}'),
                      if (item.deactivatedAt != null)
                        Text(
                          'Dinonaktifkan: ${formatMobileDate(item.deactivatedAt)}',
                        ),
                      if (item.inactiveReason != null)
                        Text('Alasan: ${item.inactiveReason}'),
                    ],
                  ),
                ),
              ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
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

String _message(Object error) => error is AppException
    ? error.userMessage
    : 'Operasi tidak dapat diselesaikan.';
