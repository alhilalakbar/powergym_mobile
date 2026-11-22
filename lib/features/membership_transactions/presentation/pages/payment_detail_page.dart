import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/attachment_preview.dart';
import 'package:powergym_mobile/widgets/confirmation_dialog.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/shared/transactions/transaction_document_preview_page.dart';
import 'package:powergym_mobile/shared/transactions/transaction_receipt_actions.dart';
import 'package:powergym_mobile/features/printer/presentation/viewmodels/printer_providers.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/viewmodels/membership_transaction_providers.dart';

class PaymentDetailPage extends ConsumerStatefulWidget {
  const PaymentDetailPage({required this.id, super.key});

  final int id;

  @override
  ConsumerState<PaymentDetailPage> createState() => _PaymentDetailPageState();
}

class _PaymentDetailPageState extends ConsumerState<PaymentDetailPage> {
  bool busy = false;
  Object? actionError;

  Future<void> _upload(MembershipPaymentModel payment) async {
    if (busy || payment.status != 'pending' || payment.method != 'qris') {
      return;
    }

    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );

    if (picked == null || !mounted) return;

    final size = picked.lengthSync() ?? await picked.length();

    final validation = validateQrisProofFile(
      name: picked.name,
      sizeBytes: size,
      path: picked.path,
    );

    if (validation != null) {
      setState(() => actionError = validation);
      return;
    }

    if (!mounted) return;

    final confirmed = await showConfirmationDialog(
      context,
      title: 'Upload bukti QRIS?',
      message: '${picked.name} (${_formatBytes(size!)})',
      confirmLabel: 'Upload',
    );

    if (!confirmed || !mounted) return;

    await _run(
      () => ref
          .read(membershipTransactionMutationProvider.notifier)
          .uploadProof(payment.id, filePath: picked.path!),
    );
  }

  Future<void> _run(Future<MembershipPaymentModel> Function() action) async {
    if (busy) return;

    setState(() {
      busy = true;
      actionError = null;
    });

    try {
      await action();

      if (mounted) {
        ref.invalidate(membershipPaymentDetailProvider(widget.id));
      }
    } catch (error) {
      if (mounted) setState(() => actionError = error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _confirm(MembershipPaymentModel payment) async {
    if (payment.method == 'qris' && !payment.proofAvailable) return;

    if (!await showConfirmationDialog(
      context,
      title: 'Konfirmasi pembayaran?',
      message: 'Status pembayaran akan diproses oleh backend.',
      confirmLabel: 'Konfirmasi',
    )) {
      return;
    }

    await _run(
      () => ref
          .read(membershipTransactionMutationProvider.notifier)
          .confirmPayment(payment.id),
    );
  }

  Future<void> _cancel(MembershipPaymentModel payment) async {
    if (!await showConfirmationDialog(
      context,
      title: 'Batalkan pembayaran?',
      message: 'Pembayaran pending akan dibatalkan oleh backend.',
      confirmLabel: 'Batalkan',
      destructive: true,
    )) {
      return;
    }

    await _run(
      () => ref
          .read(membershipTransactionMutationProvider.notifier)
          .cancelPayment(payment.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ref
          .watch(membershipPaymentDetailProvider(widget.id))
          .when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: _message(error, 'Detail pembayaran tidak dapat dimuat.'),
              onRetry: () =>
                  ref.invalidate(membershipPaymentDetailProvider(widget.id)),
            ),
            data: (item) => _PaymentDetailContent(
              item: item,
              busy: busy,
              actionError: actionError,
              onConfirm:
                  item.status == 'pending' &&
                      (item.method == 'tunai' || item.proofAvailable)
                  ? () => _confirm(item)
                  : null,
              onCancel: item.status == 'pending' ? () => _cancel(item) : null,
              onUpload: item.status == 'pending' && item.method == 'qris'
                  ? () => _upload(item)
                  : null,
              onViewProof: item.proofAvailable
                  ? () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AttachmentPreview(
                          title: 'Bukti pembayaran ${item.code}',
                          load: () => ref
                              .read(membershipTransactionRepositoryProvider)
                              .paymentProof(item.id),
                        ),
                      ),
                    )
                  : null,
              onReceipt: () async {
                final receipt = await TransactionReceiptActions.membership(
                  item,
                );

                if (!context.mounted) return;

                final selectedPrinter = ref.read(printerProvider).selected;

                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TransactionDocumentPreviewPage(
                      title: receipt.title,
                      filename: receipt.filename,
                      bytes: receipt.bytes,
                      onPrint: receipt.canPrint && selectedPrinter != null
                          ? () => TransactionReceiptActions.printMembership(
                              item,
                              selectedPrinter,
                            )
                          : receipt.canPrint
                          ? () async {
                              throw StateError(
                                'Pilih printer thermal pada Pengaturan terlebih dahulu.',
                              );
                            }
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),
    );
  }
}

class _PaymentDetailContent extends StatelessWidget {
  const _PaymentDetailContent({
    required this.item,
    required this.busy,
    required this.actionError,
    this.onConfirm,
    this.onCancel,
    this.onUpload,
    this.onViewProof,
    required this.onReceipt,
  });

  final MembershipPaymentModel item;
  final bool busy;
  final Object? actionError;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final VoidCallback? onUpload;
  final VoidCallback? onViewProof;
  final VoidCallback onReceipt;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.md),
    children: [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MobileCardHeader(title: item.code, status: item.status ?? '-'),
            const SizedBox(height: AppSpacing.sm),
            MobileMetricPair(
              label: 'Nominal pembayaran',
              value: formatMobileCurrency(item.amount),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      MobileDetailSection(
        title: 'Informasi Pembayaran',
        child: Column(
          children: [
            MobileMetaRow(
              label: 'Member',
              value:
                  item.membership?.member?.name ??
                  'Member #${item.membership?.memberId ?? item.membershipId}',
            ),
            MobileMetaRow(label: 'Metode', value: item.method.toUpperCase()),
            MobileMetaRow(
              label: 'Tanggal',
              value: formatMobileDate(item.paymentDate),
            ),
            MobileMetaRow(
              label: 'Bukti pembayaran',
              value: item.proofAvailable ? 'Tersedia' : 'Tidak tersedia',
            ),
          ],
        ),
      ),
      if (item.method == 'qris' &&
          !item.proofAvailable &&
          item.status == 'pending')
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.sm),
          child: Text('Bukti QRIS belum tersedia.'),
        ),
      if (actionError != null)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Text(
            actionError is AppException
                ? (actionError as AppException).userMessage
                : 'Transaksi gagal diproses. Silakan coba lagi.',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      if (item.membership != null) ...[
        const SizedBox(height: AppSpacing.md),
        MobileDetailSection(
          title: 'Membership yang Dibayarkan',
          child: Column(
            children: [
              MobileMetaRow(
                label: 'ID Membership',
                value: '#${item.membership!.id}',
              ),
              MobileMetaRow(
                label: 'Nama Member',
                value:
                    item.membership!.member?.name ??
                    'Member #${item.membership!.memberId}',
              ),
              MobileMetaRow(
                label: 'Paket Membership',
                value:
                    item.membership!.package?.name ??
                    'Paket #${item.membership!.packageId}',
              ),
              MobileMetaRow(
                label: 'Tanggal Mulai',
                value: formatMobileDate(item.membership!.startDate),
              ),
              MobileMetaRow(
                label: 'Tanggal Berakhir',
                value: formatMobileDate(item.membership!.endDate),
              ),
              MobileMetaRow(
                label: 'Status',
                value: _formatStatus(item.membership!.status ?? '-'),
              ),
            ],
          ),
        ),
      ],
      if (onUpload != null ||
          onViewProof != null ||
          onConfirm != null ||
          onCancel != null) ...[
        const SizedBox(height: AppSpacing.md),
        MobileDetailSection(
          title: 'Bukti dan Tindakan Pembayaran',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (onUpload != null)
                OutlinedButton(
                  onPressed: busy ? null : onUpload,
                  child: Text(
                    item.proofAvailable ? 'Ganti bukti' : 'Upload bukti',
                  ),
                ),
              if (onViewProof != null)
                OutlinedButton.icon(
                  onPressed: busy ? null : onViewProof,
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Lihat Bukti'),
                ),
              if (onConfirm != null)
                FilledButton(
                  onPressed: busy ? null : onConfirm,
                  child: Text(busy ? 'Memproses...' : 'Konfirmasi'),
                ),
              if (onCancel != null)
                OutlinedButton(
                  onPressed: busy ? null : onCancel,
                  child: const Text('Batalkan'),
                ),
            ],
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      OutlinedButton.icon(
        onPressed: busy ? null : onReceipt,
        icon: const Icon(Icons.receipt_long_outlined),
        label: const Text('Lihat Nota'),
      ),
    ],
  );
}

String _message(Object error, String fallback) =>
    error is AppException ? error.userMessage : fallback;

String _formatStatus(String status) {
  final normalized = status.trim();

  if (normalized.isEmpty || normalized == '-') return normalized;

  return '${normalized[0].toUpperCase()}${normalized.substring(1)}';
}

String? validateQrisProofFile({
  required String name,
  required int? sizeBytes,
  required String? path,
}) {
  if (path == null || path.isEmpty) {
    return 'File tidak memiliki path lokal yang dapat diunggah.';
  }

  final extension = name.contains('.')
      ? name.split('.').last.toLowerCase()
      : '';

  if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
    return 'Format bukti harus JPG, JPEG, PNG, atau WebP.';
  }

  if (sizeBytes == null) return 'Ukuran file tidak dapat dibaca.';
  if (sizeBytes > 5 * 1024 * 1024) {
    return 'Ukuran bukti maksimal 5 MB.';
  }

  return null;
}

String _formatBytes(int bytes) => bytes < 1024 * 1024
    ? '${(bytes / 1024).toStringAsFixed(1)} KB'
    : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
