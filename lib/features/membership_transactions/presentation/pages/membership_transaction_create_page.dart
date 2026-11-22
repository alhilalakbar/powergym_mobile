import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/packages/data/models/membership_package_model.dart';
import 'package:powergym_mobile/features/members/data/models/member_models.dart';
import 'package:powergym_mobile/features/members/presentation/viewmodels/member_providers.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';
import 'package:powergym_mobile/core/nfc/nfc_reader.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/viewmodels/membership_transaction_providers.dart';

class MembershipTransactionCreatePage extends ConsumerStatefulWidget {
  const MembershipTransactionCreatePage({super.key, this.memberId});
  final int? memberId;

  @override
  ConsumerState<MembershipTransactionCreatePage> createState() =>
      _MembershipTransactionCreatePageState();
}

class _MembershipTransactionCreatePageState
    extends ConsumerState<MembershipTransactionCreatePage> {
  MemberModel? member;
  MembershipPackageModel? package;
  MembershipModel? createdMembership;
  String method = 'tunai';
  Object? error;
  bool saving = false;
  bool scanning = false;
  Object? scanError;
  final nfcReader = NfcReader();

  @override
  void initState() {
    super.initState();
    if (widget.memberId != null) {
      Future.microtask(() async {
        final loaded = await ref.read(
          memberDetailProvider(widget.memberId!).future,
        );
        if (mounted) setState(() => member = loaded);
      });
    }
  }

  Future<void> _chooseMember() async {
    final selected = await showModalBottomSheet<MemberModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _MemberPicker(),
    );
    if (selected != null && mounted) setState(() => member = selected);
  }

  Future<void> _scanCard() async {
    if (saving || createdMembership != null || scanning) return;
    setState(() {
      scanning = true;
      scanError = null;
    });
    try {
      if (!await nfcReader.isAvailable()) {
        throw StateError('NFC tidak tersedia atau belum diaktifkan.');
      }
      final uid = await nfcReader.scanUid();
      final resolution = await ref
          .read(membershipTransactionRepositoryProvider)
          .resolveMemberByRfid(uid);
      if (mounted) {
        setState(() {
          member = MemberModel(
            id: resolution.memberId,
            code: resolution.memberCode,
            name: resolution.memberName,
            registrationDate: resolution.registrationDate,
            status: resolution.memberStatus,
          );
          scanError = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => scanError = e);
    } finally {
      if (mounted) setState(() => scanning = false);
    }
  }

  Future<void> _choosePackage() async {
    final selected = await showModalBottomSheet<MembershipPackageModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _PackagePicker(),
    );
    if (selected != null && mounted) setState(() => package = selected);
  }

  Future<void> _submit() async {
    if (saving) return;
    if (createdMembership == null && (member == null || package == null)) {
      setState(
        () => error = const ValidationException.withContext(
          message: 'Pilih member dan paket membership terlebih dahulu.',
        ),
      );
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final controller = ref.read(
        membershipTransactionMutationProvider.notifier,
      );
      final membership =
          createdMembership ??
          await controller.createMembership(
            memberId: member!.id,
            packageId: package!.id,
          );
      if (createdMembership == null && mounted) {
        setState(() => createdMembership = membership);
      }
      final payment = await controller.createPayment(
        membershipId: membership.id,
        method: method,
      );
      if (mounted) context.go('/membership-payments/${payment.id}');
    } catch (e) {
      if (mounted) setState(() => error = e);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _SelectionCard(
          label: 'Member',
          value: member == null
              ? 'Pilih member'
              : '${member!.name} · ${member!.code}',
          onTap: saving || createdMembership != null ? null : _chooseMember,
        ),
        const SizedBox(height: AppSpacing.xs),
        OutlinedButton.icon(
          onPressed: saving || createdMembership != null || scanning
              ? null
              : _scanCard,
          icon: scanning
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.nfc_outlined),
          label: Text(scanning ? 'Membaca kartu...' : 'Scan Kartu RFID'),
        ),
        if (scanError != null)
          Text(
            scanError is AppException
                ? (scanError as AppException).userMessage
                : '$scanError',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: AppSpacing.sm),
        _SelectionCard(
          label: 'Paket membership aktif',
          value: package == null ? 'Pilih paket' : package!.name,
          onTap: saving || createdMembership != null ? null : _choosePackage,
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          initialValue: method,
          decoration: const InputDecoration(labelText: 'Metode pembayaran'),
          items: const [
            DropdownMenuItem(value: 'tunai', child: Text('Tunai')),
            DropdownMenuItem(value: 'qris', child: Text('QRIS')),
          ],
          onChanged: saving || createdMembership != null
              ? null
              : (value) => setState(() => method = value!),
        ),
        if (createdMembership != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Membership #${createdMembership!.id} sudah dibuat. Pembayaran belum berhasil; Anda dapat mencoba lagi tanpa membuat membership baru.',
          ),
        ],
        if (error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            error is AppException
                ? (error as AppException).userMessage
                : '$error',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          onPressed: saving ? null : _submit,
          child: saving
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  createdMembership == null
                      ? 'Buat transaksi'
                      : 'Ulangi pembayaran',
                ),
        ),
      ],
    ),
  );
}

class _SelectionCard extends StatelessWidget {
  const _SelectionCard({required this.label, required this.value, this.onTap});
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(value),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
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
    final async = ref.watch(
      memberListProvider(MemberListQuery(search: search)),
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Cari member'),
              onChanged: (value) => setState(() => search = value.trim()),
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: async.when(
                loading: () => const LoadingState(),
                error: (error, _) => ErrorState(
                  message: error is AppException
                      ? error.userMessage
                      : 'Member tidak dapat dimuat.',
                  onRetry: () => ref.invalidate(
                    memberListProvider(MemberListQuery(search: search)),
                  ),
                ),
                data: (result) => result.items.isEmpty
                    ? const EmptyState(message: 'Member tidak ditemukan.')
                    : ListView(
                        shrinkWrap: true,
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
    );
  }
}

class _PackagePicker extends ConsumerStatefulWidget {
  const _PackagePicker();
  @override
  ConsumerState<_PackagePicker> createState() => _PackagePickerState();
}

class _PackagePickerState extends ConsumerState<_PackagePicker> {
  String search = '';
  @override
  Widget build(BuildContext context) {
    final async = ref.watch(
      cashierMembershipPackagesProvider(
        CashierMembershipPackageQuery(search: search),
      ),
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Cari paket aktif'),
              onChanged: (value) => setState(() => search = value.trim()),
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: async.when(
                loading: () => const LoadingState(),
                error: (error, _) => ErrorState(
                  message: error is AppException
                      ? error.userMessage
                      : 'Paket tidak dapat dimuat.',
                  onRetry: () => ref.invalidate(
                    cashierMembershipPackagesProvider(
                      CashierMembershipPackageQuery(search: search),
                    ),
                  ),
                ),
                data: (result) => result.items.isEmpty
                    ? const EmptyState(
                        message: 'Tidak ada paket membership aktif.',
                      )
                    : ListView(
                        shrinkWrap: true,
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
    );
  }
}
