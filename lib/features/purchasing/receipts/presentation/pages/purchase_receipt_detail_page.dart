import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/features/purchasing/receipts/data/models/purchase_receipt_models.dart';
import 'package:powergym_mobile/features/purchasing/receipts/presentation/viewmodels/purchase_receipt_providers.dart';

class PurchaseReceiptDetailPage extends ConsumerWidget {
  const PurchaseReceiptDetailPage({
    required this.id,
    super.key,
  });

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receiptAsync = ref.watch(purchaseReceiptDetailProvider(id));

    return Scaffold(
      body: SafeArea(
        child: receiptAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Detail penerimaan tidak dapat dimuat.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: () {
                      ref.invalidate(purchaseReceiptDetailProvider(id));
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          ),
          data: (receipt) => _buildContent(context, receipt),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    PurchaseReceiptModel receipt,
  ) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _section(
          context,
          'Identitas penerimaan',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                receipt.code,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    formatMobileDate(receipt.date),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        _section(
          context,
          'Referensi pembelian',
          Column(
            children: [
              _field('Kode pembelian', receipt.purchaseCode),
              _field('Supplier', receipt.supplier),
              _field(
                'Kode supplier',
                receipt.supplierCode.isEmpty
                    ? 'Tidak tersedia'
                    : receipt.supplierCode,
              ),
            ],
          ),
        ),
        _section(
          context,
          'Informasi penerimaan',
          Column(
            children: [
              _field('Penerima', receipt.receiverName),
              _field(
                'Catatan',
                receipt.note?.trim().isNotEmpty == true
                    ? receipt.note!
                    : 'Tidak ada catatan',
              ),
            ],
          ),
        ),
        _section(
          context,
          'Ringkasan',
          Row(
            children: [
              Expanded(
                child: MobileMetricPair(
                  label: 'Jenis produk',
                  value: formatMobileQuantity(
                    receipt.productTypeCount,
                  ),
                ),
              ),
              Expanded(
                child: MobileMetricPair(
                  label: 'Total diterima',
                  value:
                      '${formatMobileQuantity(receipt.totalQuantity)} unit',
                ),
              ),
            ],
          ),
        ),
        _section(
          context,
          'Rincian produk',
          Column(
            children: [
              for (final detail in receipt.details)
                _detailCard(context, detail),
            ],
          ),
        ),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    Widget child,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            child,
          ],
        ),
      ),
    );
  }

  Widget _field(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: MobileMetaRow(
        label: label,
        value: value,
      ),
    );
  }

  Widget _detailCard(
    BuildContext context,
    PurchaseReceiptDetailModel detail,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              detail.productName,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              detail.productCode,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            _field(
              'Diterima',
              '${formatMobileQuantity(detail.quantity)} unit',
            ),
            _field(
              'Sisa batch FIFO',
              '${formatMobileQuantity(detail.remainingBatch)} unit',
            ),
          ],
        ),
      ),
    );
  }
}
