import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/app_button.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/confirmation_dialog.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/viewmodels/membership_transaction_providers.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';
import 'package:powergym_mobile/features/members/data/models/member_models.dart';
import 'package:powergym_mobile/features/members/presentation/viewmodels/member_providers.dart';

class MemberDetailPage extends ConsumerWidget {
  const MemberDetailPage({required this.memberId, super.key});

  final int memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(memberDetailProvider(memberId));

    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => const LoadingState(),
          error: (error, _) => ErrorState(
            message: error is AppException
                ? error.userMessage
                : 'Detail member tidak dapat dimuat.',
            onRetry: () => ref.invalidate(memberDetailProvider(memberId)),
          ),
          data: (member) => _content(context, ref, member),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, MemberModel member) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MobileCardHeader(
                title: member.name,
                status: _memberStatusLabel(member.status),
              ),
              const SizedBox(height: AppSpacing.sm),
              MobileMetaRow(label: 'Kode Member', value: member.code),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Detail Member',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              MobileMetaRow(
                label: 'Tanggal Daftar',
                value: formatMobileDate(member.registrationDate),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        PrimaryActionButton(
          label: 'Edit',
          icon: Icons.edit_outlined,
          onPressed: () async {
            final changed = await context.push(
              '/members/$memberId/edit',
              extra: member,
            );

            if (changed == true && context.mounted) {
              ref.invalidate(memberDetailProvider(memberId));
              ref.invalidate(memberListProvider);
            }
          },
        ),

        if (member.status == 'aktif' && _canDeactivate(ref)) ...[
          const SizedBox(height: AppSpacing.sm),
          SecondaryActionButton(
            label: 'Hapus',
            icon: Icons.delete_outline,
            onPressed: () => _deactivate(context, ref, member),
          ),
        ],

        if (_isKasir(ref)) ...[
          const SizedBox(height: AppSpacing.md),

          FilledButton(
            onPressed: () =>
                context.push('/membership-transactions/new?memberId=$memberId'),
            child: const Text('Buat Transaksi Membership'),
          ),

          const SizedBox(height: AppSpacing.sm),

          OutlinedButton(
            onPressed: () => _showMembershipHistory(context, ref, memberId),
            child: const Text('Riwayat Membership'),
          ),

          const SizedBox(height: AppSpacing.sm),

          OutlinedButton(
            onPressed: () => _showPaymentHistory(context, ref, memberId),
            child: const Text('Riwayat Pembayaran'),
          ),
        ],
      ],
    );
  }

  bool _canDeactivate(WidgetRef ref) {
    final role = ref.read(authControllerProvider).user?.roleName;
    return role == 'Owner' || role == 'Admin';
  }

  bool _isKasir(WidgetRef ref) {
    return ref.read(authControllerProvider).user?.roleName == 'Kasir';
  }

  Future<void> _showMembershipHistory(
    BuildContext context,
    WidgetRef ref,
    int id,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _MemberHistorySheet(
        title: 'Riwayat Membership',
        memberId: id,
        membership: true,
      ),
    );
  }

  Future<void> _showPaymentHistory(
    BuildContext context,
    WidgetRef ref,
    int id,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _MemberHistorySheet(
        title: 'Riwayat Pembayaran',
        memberId: id,
        membership: false,
      ),
    );
  }

  Future<void> _deactivate(
    BuildContext context,
    WidgetRef ref,
    MemberModel member,
  ) async {
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Hapus member?',
      message: 'Data akan dihapus dari daftar operasional dan dipindahkan ke Recycle Bin. Data masih dapat dipulihkan dan histori tetap tersimpan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );

    if (!confirmed || !context.mounted) {
      return;
    }

    try {
      await ref.read(memberRepositoryProvider).deactivateMember(member.id);

      ref.invalidate(memberDetailProvider(member.id));
      ref.invalidate(memberListProvider);

      if (!context.mounted) {
        return;
      }

      context.pop();
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is AppException
                ? error.userMessage
                : 'Member gagal dinonaktifkan.',
          ),
        ),
      );
    }
  }
}

String _memberStatusLabel(String status) =>
    switch (status.trim().toLowerCase()) {
      'aktif' => 'Aktif',
      'nonaktif' => 'Nonaktif',
      _ => status,
    };

class _MemberHistorySheet extends ConsumerWidget {
  const _MemberHistorySheet({
    required this.title,
    required this.memberId,
    required this.membership,
  });

  final String title;
  final int memberId;
  final bool membership;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = MemberTransactionHistoryQuery(memberId: memberId);

    final state = membership
        ? ref.watch(memberMembershipHistoryProvider(query))
        : ref.watch(memberPaymentHistoryProvider(query));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: MediaQuery.sizeOf(context).height * .62,
              child: state.when(
                loading: () => const LoadingState(),
                error: (error, _) => ErrorState(
                  message: error is AppException
                      ? error.userMessage
                      : 'Riwayat tidak dapat dimuat.',
                  onRetry: () {
                    if (membership) {
                      ref.invalidate(memberMembershipHistoryProvider(query));
                    } else {
                      ref.invalidate(memberPaymentHistoryProvider(query));
                    }
                  },
                ),
                data: (result) => result.items.isEmpty
                    ? const EmptyState(message: 'Belum ada riwayat.')
                    : ListView.separated(
                        itemCount: result.items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final item = result.items[index];

                          return AppCard(
                            child: membership
                                ? _membershipHistoryCard(
                                    context,
                                    item as MembershipModel,
                                  )
                                : _paymentHistoryCard(
                                    context,
                                    item as MembershipPaymentModel,
                                  ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _membershipHistoryCard(BuildContext context, MembershipModel item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Membership #${item.id}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        _historyField('Nama paket', item.package?.name ?? 'Tidak tersedia'),
        _historyField('Tanggal mulai', formatMobileDate(item.startDate)),
        _historyField('Tanggal berakhir', formatMobileDate(item.endDate)),
        _historyField(
          'Durasi',
          item.packageDurationSnapshot == null
              ? 'Tidak tersedia'
              : '${item.packageDurationSnapshot} bulan',
        ),
        _historyField(
          'Harga paket snapshot',
          formatMobileCurrency(item.packagePriceSnapshot),
        ),
        _historyField('Status membership', item.status ?? 'Tidak tersedia'),
      ],
    );
  }

  Widget _paymentHistoryCard(
    BuildContext context,
    MembershipPaymentModel item,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(item.code, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        _historyField('Tanggal pembayaran', formatMobileDate(item.paymentDate)),
        _historyField('Jumlah pembayaran', formatMobileCurrency(item.amount)),
        _historyField('Metode pembayaran', item.method),
        _historyField('Status pembayaran', item.status ?? 'Tidak tersedia'),
        _historyField(
          'Bukti pembayaran',
          item.proofAvailable ? 'Tersedia' : 'Tidak tersedia',
        ),
      ],
    );
  }

  Widget _historyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text('$label: $value'),
    );
  }
}
