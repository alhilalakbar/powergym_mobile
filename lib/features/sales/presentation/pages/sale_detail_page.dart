import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/attachment_preview.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/shared/transactions/transaction_document_preview_page.dart';
import 'package:powergym_mobile/shared/transactions/transaction_receipt_actions.dart';
import 'package:powergym_mobile/features/printer/presentation/viewmodels/printer_providers.dart';
import 'package:powergym_mobile/features/sales/data/models/sales_models.dart';
import 'package:powergym_mobile/features/sales/presentation/viewmodels/sales_providers.dart';

class SaleDetailPage extends ConsumerStatefulWidget {
  const SaleDetailPage({required this.id, super.key});
  final int id;

  @override
  ConsumerState<SaleDetailPage> createState() => _SaleDetailPageState();
}

class _SaleDetailPageState extends ConsumerState<SaleDetailPage> {
  Object? actionError;
  bool busy = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ref
        .watch(saleDetailProvider(widget.id))
        .when(
          loading: () => const LoadingState(),
          error: (error, _) => ErrorState(
            message: _message(error),
            onRetry: () => ref.invalidate(saleDetailProvider(widget.id)),
          ),
          data: (sale) => ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              _detail(sale),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: busy
                    ? null
                    : () async {
                        final navigator = Navigator.of(context);
                        final selectedPrinter = ref
                            .read(printerProvider)
                            .selected;
                        final receipt = await TransactionReceiptActions.sales(
                          sale,
                        );
                        if (!mounted) return;
                        final page = TransactionDocumentPreviewPage(
                          title: receipt.title,
                          filename: receipt.filename,
                          bytes: receipt.bytes,
                          onPrint: receipt.canPrint && selectedPrinter != null
                              ? () => TransactionReceiptActions.printSales(
                                  sale,
                                  selectedPrinter,
                                )
                              : receipt.canPrint
                              ? () async {
                                  throw StateError(
                                    'Pilih printer thermal pada Pengaturan terlebih dahulu.',
                                  );
                                }
                              : null,
                        );
                        await navigator.push(
                          MaterialPageRoute<void>(builder: (_) => page),
                        );
                      },
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Lihat Nota'),
              ),
              if (actionError != null)
                Text(
                  _message(actionError!),
                  style: const TextStyle(color: Colors.red),
                ),
              if (sale.status == 'pending') ...[
                if (sale.method == 'qris')
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => _upload(sale),
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                      sale.proofAvailable ? 'Ganti bukti' : 'Upload bukti',
                    ),
                  ),
                if (sale.method == 'tunai' || sale.proofAvailable)
                  FilledButton(
                    onPressed: busy ? null : () => _confirm(sale),
                    child: const Text('Konfirmasi'),
                  ),
                TextButton(
                  onPressed: busy ? null : () => _cancel(sale),
                  child: const Text('Batalkan'),
                ),
              ],
            ],
          ),
        ),
  );

  Widget _detail(SaleModel sale) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MobileCardHeader(title: sale.code, status: sale.status),
            const SizedBox(height: AppSpacing.sm),
            MobileMetricPair(
              label: 'Total transaksi',
              value: formatMobileCurrency(sale.total),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      MobileDetailSection(
        title: 'Informasi Penjualan',
        child: Column(
          children: [
            MobileMetaRow(
              label: 'Tanggal',
              value: formatMobileDate(sale.saleDate),
            ),
            MobileMetaRow(label: 'Metode', value: sale.method.toUpperCase()),
            MobileMetaRow(
              label: 'Bukti pembayaran',
              value: sale.proofAvailable ? 'Tersedia' : 'Tidak tersedia',
            ),
            if (sale.proofAvailable)
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AttachmentPreview(
                        title: 'Bukti pembayaran ${sale.code}',
                        load: () =>
                            ref.read(salesRepositoryProvider).proof(sale.id),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Lihat Bukti'),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      MobileDetailSection(
        title: 'Rincian produk',
        child: Column(
          children: [
            for (final detail in sale.details)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail.product?.name ?? 'Produk #${detail.productId}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      MobileMetaRow(
                        label: 'Kuantitas',
                        value: formatMobileQuantity(detail.quantity),
                      ),
                      MobileMetaRow(
                        label: 'Harga satuan',
                        value: formatMobileCurrency(detail.unitPrice),
                      ),
                      MobileMetricPair(
                        label: 'Subtotal',
                        value: formatMobileCurrency(detail.subtotal),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Future<void> _upload(SaleModel sale) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    final path = result.isEmpty ? null : result.first.path;
    if (path == null) return;
    if (await File(path).length() > 5 * 1024 * 1024) {
      setState(
        () => actionError = const ApiException('Ukuran bukti maksimal 5 MB.'),
      );
      return;
    }
    await _run(
      () => ref.read(salesMutationProvider.notifier).uploadProof(sale.id, path),
    );
  }

  Future<void> _confirm(SaleModel sale) =>
      _run(() => ref.read(salesMutationProvider.notifier).confirm(sale.id));

  Future<void> _cancel(SaleModel sale) =>
      _run(() => ref.read(salesMutationProvider.notifier).cancel(sale.id));

  Future<void> _run(Future<Object?> Function() action) async {
    setState(() {
      busy = true;
      actionError = null;
    });
    try {
      await action();
      ref.invalidate(saleDetailProvider(widget.id));
    } catch (e) {
      if (mounted) setState(() => actionError = e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}

String _message(Object error) => error is AppException
    ? error.userMessage
    : 'Operasi penjualan tidak dapat diselesaikan.';
