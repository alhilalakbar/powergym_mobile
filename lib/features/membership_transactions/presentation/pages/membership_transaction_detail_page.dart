import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/viewmodels/membership_transaction_providers.dart';

class MembershipTransactionDetailPage extends ConsumerWidget {
  const MembershipTransactionDetailPage({required this.id, super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: ref
          .watch(membershipDetailProvider(id))
          .when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: _message(error, 'Detail membership tidak dapat dimuat.'),
              onRetry: () => ref.invalidate(membershipDetailProvider(id)),
            ),
            data: (item) => _MembershipDetailContent(item: item),
          ),
    );
  }
}

class _MembershipDetailContent extends StatelessWidget {
  const _MembershipDetailContent({required this.item});
  final MembershipModel item;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.md),
    children: [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MobileCardHeader(
              title: item.member?.name ?? 'Member #${item.memberId}',
              status: item.status ?? '-',
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              item.package?.name ?? 'Paket #${item.packageId}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      MobileDetailSection(
        title: 'Detail Keanggotaan',
        child: Column(
          children: [
            MobileMetaRow(
              label: 'Tanggal mulai',
              value: formatMobileDate(item.startDate),
            ),
            MobileMetaRow(
              label: 'Tanggal berakhir',
              value: formatMobileDate(item.endDate),
            ),
            MobileMetaRow(
              label: 'Durasi Paket Saat Pendaftaran',
              value: item.packageDurationSnapshot == null
                  ? '-'
                  : '${item.packageDurationSnapshot} bulan',
            ),
            MobileMetaRow(
              label: 'Harga Paket Saat Pendaftaran',
              value: formatMobileCurrency(item.packagePriceSnapshot),
            ),
          ],
        ),
      ),
      if (item.payment != null) ...[
        const SizedBox(height: AppSpacing.md),
        _PaymentSummary(payment: item.payment!),
      ],
    ],
  );
}

class _PaymentSummary extends StatelessWidget {
  const _PaymentSummary({required this.payment});
  final MembershipPaymentModel payment;

  @override
  Widget build(BuildContext context) => MobileDetailSection(
    title: 'Pembayaran Terkait',
    child: Column(
      children: [
        MobileMetaRow(label: 'Kode', value: payment.code),
        MobileMetaRow(
          label: 'Nominal',
          value: formatMobileCurrency(payment.amount),
        ),
        MobileMetaRow(label: 'Metode', value: payment.method.toUpperCase()),
        MobileMetaRow(
          label: 'Tanggal',
          value: formatMobileDate(payment.paymentDate),
        ),
        MobileMetaRow(
          label: 'Bukti',
          value: payment.proofAvailable ? 'Tersedia' : 'Tidak tersedia',
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text('Status: ${payment.status ?? '-'}'),
        ),
      ],
    ),
  );
}

String _message(Object error, String fallback) =>
    error is AppException ? error.userMessage : fallback;
