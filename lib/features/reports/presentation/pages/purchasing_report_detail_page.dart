import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/attachment_preview.dart';
import 'package:powergym_mobile/features/reports/presentation/viewmodels/report_providers.dart';
import 'package:powergym_mobile/features/reports/data/models/report_models.dart';
import 'package:powergym_mobile/features/reports/presentation/formatters/report_value_formatter.dart';

class PurchasingReportDetailPage extends ConsumerWidget {
  const PurchasingReportDetailPage({required this.id, super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: ref
          .watch(purchasingReportDetailProvider(id))
          .when(
            loading: () => const LoadingState(),
            error: (e, _) => ErrorState(
              message: 'Gagal memuat detail: $e',
              onRetry: () => ref.invalidate(purchasingReportDetailProvider(id)),
            ),
            data: (p) => _body(context, ref, p),
          ),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, PurchasingReport p) {
    final children = <Widget>[
      AppCard(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.code, style: Theme.of(context).textTheme.titleLarge),
              Text('Tanggal: ${formatMobileDate(p.date)}'),
              Text('Supplier: ${p.supplier}'),
              Text('Permintaan: ${p.requestCode}'),
              Text('Metode: ${reportPaymentMethodLabel(p.paymentMethod)}'),
              Text('Total: ${formatMobileCurrency(p.total)}'),
              Text(
                'Status Pembelian: ${reportStatusLabel(p.purchaseStatus)}\n'
                'Status Pembayaran: ${reportStatusLabel(p.paymentStatus)}\n'
                'Status Penerimaan: ${reportStatusLabel(p.receiptStatus)}',
              ),
              if (p.hasSupplierNote)
                _doc(context, ref, p, 'bukti_nota', 'Lihat nota'),
              if (p.hasPaymentProof)
                _doc(
                  context,
                  ref,
                  p,
                  'bukti_pembayaran',
                  'Lihat bukti pembayaran',
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text('Produk', style: Theme.of(context).textTheme.titleMedium),
    ];
    children.addAll(
      p.details.map(
        (d) => AppCard(
          child: ListTile(
            title: Text(_productName(d)),
            subtitle: Text(
              'Jumlah dipesan: ${formatMobileQuantity(d['jumlah_dipesan'] ?? d['jumlah'])}',
            ),
            trailing: Text(formatMobileCurrency(d['subtotal'])),
          ),
        ),
      ),
    );
    children.add(
      Text(
        'Riwayat penerimaan',
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
    children.addAll(
      p.receipts.map(
        (r) => ListTile(
          title: Text('${r['kode_penerimaan'] ?? r['code'] ?? 'Penerimaan'}'),
          subtitle: Text(
            formatMobileDate(r['tanggal_penerimaan'] ?? r['date']?.toString()),
          ),
        ),
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: children,
    );
  }

  Widget _doc(
    BuildContext context,
    WidgetRef ref,
    PurchasingReport p,
    String type,
    String label,
  ) {
    return TextButton.icon(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AttachmentPreview(
            title: label,
            load: () =>
                ref.read(reportRepositoryProvider).purchaseDocument(p.id, type),
          ),
        ),
      ),
      icon: const Icon(Icons.visibility_outlined),
      label: Text(label),
    );
  }

  String _productName(Map<String, dynamic> d) {
    final product = d['product'] is Map
        ? (d['product'] as Map)['nama_produk']
        : null;
    final legacy = d['produk'] is Map
        ? (d['produk'] as Map)['nama_produk']
        : null;
    return '${product ?? legacy ?? d['nama_produk'] ?? 'Produk'}';
  }
}
