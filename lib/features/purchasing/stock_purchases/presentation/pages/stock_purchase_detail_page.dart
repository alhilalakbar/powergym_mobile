import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/attachment_preview.dart';
import 'package:powergym_mobile/widgets/confirmation_dialog.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/widgets/status_badge.dart';
import 'package:powergym_mobile/features/purchasing/shared/presentation/pages/purchase_document_preview_page.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/purchasing/stock_purchases/data/models/stock_purchase_models.dart'
    as stock_models;
import 'package:powergym_mobile/features/purchasing/stock_purchases/presentation/viewmodels/stock_purchase_providers.dart';

class StockPurchaseDetailPage extends ConsumerWidget {
  const StockPurchaseDetailPage({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(stockPurchaseDetailProvider(id));

    return SafeArea(
      child: async.when(
        loading: () => const LoadingState(),
        error: (error, _) => ErrorState(
          message: error is AppException
              ? error.userMessage
              : 'Detail pembelian tidak dapat dimuat.',
          onRetry: () {
            ref.invalidate(stockPurchaseDetailProvider(id));
          },
        ),
        data: (purchase) => _Content(purchase: purchase),
      ),
    );
  }
}

class _Content extends ConsumerStatefulWidget {
  const _Content({required this.purchase});

  final stock_models.StockPurchaseModel purchase;

  @override
  ConsumerState<_Content> createState() => _ContentState();
}

class _ContentState extends ConsumerState<_Content> {
  bool _busy = false;
  String? _uploadingType;

  stock_models.StockPurchaseModel get purchase => widget.purchase;

  bool get _admin => ref.watch(authControllerProvider).user?.isAdmin == true;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);

    try {
      await action();
    } catch (error) {
      if (mounted) _message(error);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _message(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error is AppException ? error.userMessage : 'Tindakan gagal.',
        ),
      ),
    );
  }

  void _refresh() {
    ref.invalidate(stockPurchaseDetailProvider(purchase.id));
    ref.invalidate(stockPurchaseListProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pembelian berhasil diperbarui.')),
    );
  }

  Future<void> _confirm() async {
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Konfirmasi pesanan?',
      message: 'Pesanan akan berubah menjadi Dipesan dan kuota approval akan dikunci.',
      confirmLabel: 'Konfirmasi',
    );

    if (!confirmed || !mounted) return;

    await _run(() async {
      await ref.read(stockPurchaseRepositoryProvider).confirm(purchase.id);

      _refresh();
    });
  }

  Future<void> _cancel() async {
    final controller = TextEditingController();

    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Alasan pembatalan'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Alasan'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(dialogContext, controller.text.trim());
              }
            },
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (reason == null || !mounted) return;

    await _run(() async {
      await ref
          .read(stockPurchaseRepositoryProvider)
          .cancel(purchase.id, reason: reason);

      _refresh();
    });
  }

  Future<void> _pay() async {
    String? path;

    if (purchase.paymentMethod == 'transfer') {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      path = result.isEmpty ? null : result.single.path;

      if (path == null) return;
    } else {
      final confirmed = await showConfirmationDialog(
        context,
        title: 'Lunasi pembelian?',
        message: 'Pembayaran tunai akan dicatat sebagai lunas.',
        confirmLabel: 'Bayar',
      );

      if (!confirmed || !mounted) return;
    }

    await _run(() async {
      await ref
          .read(stockPurchaseRepositoryProvider)
          .pay(purchase.id, filePath: path);

      _refresh();
    });
  }

  Future<void> _receive() async {
    final result = await showModalBottomSheet<List<Map<String, int>>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ReceiptForm(purchase: purchase),
    );

    if (result == null || !mounted) return;

    await _run(() async {
      await ref
          .read(stockPurchaseRepositoryProvider)
          .receive(purchase.id, details: result);

      _refresh();
    });
  }

  Future<void> _uploadDocument(String type, String label) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result.isEmpty || !mounted) return;

    final file = result.single;
    final path = file.path;

    if (path == null) return;

    final extension = (file.extension ?? '').toLowerCase();

    if (await File(path).length() > 5 * 1024 * 1024) {
      _message(const ApiException('Ukuran dokumen maksimal 5 MB.'));
      return;
    }

    if (!const {'pdf', 'jpg', 'jpeg', 'png'}.contains(extension)) {
      _message(
        const ApiException('Format dokumen harus PDF, JPG, JPEG, atau PNG.'),
      );
      return;
    }

    setState(() => _uploadingType = type);

    try {
      await ref
          .read(stockPurchaseRepositoryProvider)
          .uploadDocument(purchase.id, type: type, filePath: path);

      if (mounted) {
        ref.invalidate(stockPurchaseDetailProvider(purchase.id));

        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$label berhasil diunggah.')));
      }
    } catch (error) {
      if (mounted) _message(error);
    } finally {
      if (mounted) {
        setState(() => _uploadingType = null);
      }
    }
  }

  void _preview(String type, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AttachmentPreview(
          title: title,
          load: () => ref
              .read(stockPurchaseRepositoryProvider)
              .downloadDocument(purchase.id, type),
        ),
      ),
    );
  }

  Future<void> _documentOutput(String type, String title) async {
    try {
      final bytes = await ref
          .read(stockPurchaseRepositoryProvider)
          .downloadDocument(purchase.id, type);

      if (!mounted) return;

      final isPdf =
          bytes.length >= 5 && String.fromCharCodes(bytes.take(5)) == '%PDF-';

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PurchaseDocumentPreviewPage(
            title: title,
            filename: '$type-${purchase.code}.${isPdf ? 'pdf' : 'jpg'}',
            bytes: bytes,
            contentType: isPdf ? 'application/pdf' : 'image/jpeg',
          ),
        ),
      );
    } catch (error) {
      if (mounted) _message(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = purchase.purchaseStatus == 'draft';
    final ordered = purchase.purchaseStatus == 'dipesan';

    final canReceive =
        _admin &&
        ordered &&
        purchase.receiptStatus != 'selesai_diterima' &&
        purchase.details.any(
          (detail) => detail.quantity > detail.receivedQuantity,
        );

    final canCancel =
        _admin &&
        purchase.purchaseStatus != 'dibatalkan' &&
        purchase.paymentStatus != 'lunas' &&
        purchase.receipts.isEmpty;

    final canPay = _admin && ordered && purchase.paymentStatus == 'belum_lunas';

    final canEdit = _admin && draft && purchase.receipts.isEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      children: [
        _section(
          context,
          'Identitas & status transaksi',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MobileCardHeader(
                title: purchase.code,
                titleStyle: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                formatMobileDate(purchase.purchaseDate),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Divider(height: AppSpacing.lg),
              Text(
                'Status transaksi',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _status(
                    'Pembelian',
                    _purchaseLabel(purchase.purchaseStatus),
                    _purchaseColor(purchase.purchaseStatus),
                  ),
                  _status(
                    'Pembayaran',
                    _paymentLabel(purchase.paymentStatus),
                    _paymentColor(purchase.paymentStatus),
                  ),
                  _status(
                    'Penerimaan',
                    _receiptLabel(purchase.receiptStatus),
                    _receiptColor(purchase.receiptStatus),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        _section(
          context,
          'Total pembelian',
          MobileMetricPair(
            label: 'Total Pembelian',
            value: formatMobileCurrency(purchase.total),
            valueColor: AppColors.primary,
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        _section(
          context,
          'Informasi pembelian',
          Column(
            children: [
              _field(
                'Metode pembayaran',
                _paymentMethodLabel(purchase.paymentMethod),
              ),
              _field('Permintaan sumber', purchase.request?.code ?? '—'),
              _field(
                'Status permintaan',
                _requestStatusLabel(purchase.request?.status),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        _section(
          context,
          'Supplier',
          Column(
            children: [
              _field('Nama supplier', purchase.supplier?.name ?? '—'),
              _field('Kode supplier', purchase.supplier?.code ?? '—'),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        _documents(context),

        const SizedBox(height: AppSpacing.md),

        _section(
          context,
          'Rincian produk',
          Column(
            children: [
              for (final detail in purchase.details)
                _productCard(context, detail),
            ],
          ),
        ),

        if (purchase.receipts.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          _section(
            context,
            'Riwayat penerimaan',
            Column(
              children: [
                for (final receipt in purchase.receipts)
                  _receiptCard(context, receipt),
              ],
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.md),

        _actions(
          context,
          draft: draft,
          canReceive: canReceive,
          canPay: canPay,
          canCancel: canCancel,
          canEdit: canEdit,
        ),
      ],
    );
  }

  Widget _section(BuildContext context, String title, Widget child) {
    return MobileDetailSection(title: title, child: child);
  }

  Widget _field(String label, String value) {
    return MobileMetaRow(label: label, value: value);
  }

  Widget _status(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
        const SizedBox(height: AppSpacing.xxs),
        StatusBadge(label: value, color: color),
      ],
    );
  }

  Widget _documents(BuildContext context) {
    return _section(
      context,
      'Dokumen transaksi',
      Column(
        children: [
          _documentRow(
            label: 'Nota Supplier',
            available: purchase.supplierNoteAvailable,
            type: 'bukti_nota',
            icon: Icons.description_outlined,
            optionalLabel: 'Belum tersedia',
          ),
          const Divider(height: AppSpacing.lg),
          if (purchase.paymentMethod == 'tunai')
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.payments_outlined,
                    color: AppColors.textSecondary,
                    size: 22,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bukti Pembayaran',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Tidak diperlukan untuk transaksi tunai.',
                          softWrap: true,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            _documentRow(
              label: 'Bukti Pembayaran',
              available: purchase.paymentProofAvailable,
              type: 'bukti_pembayaran',
              icon: Icons.receipt_long_outlined,
              optionalLabel: 'Belum tersedia',
            ),
        ],
      ),
    );
  }

  Widget _documentRow({
    required String label,
    required bool available,
    required String type,
    required IconData icon,
    required String optionalLabel,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.textSecondary, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      available ? 'Dokumen tersedia' : optionalLabel,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (available)
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                TextButton.icon(
                  onPressed: _busy ? null : () => _preview(type, label),
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Preview'),
                ),
                TextButton.icon(
                  onPressed: _busy ? null : () => _documentOutput(type, label),
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Simpan/Bagikan'),
                ),
              ],
            )
          else if (_admin)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _busy || _uploadingType != null
                    ? null
                    : () => _uploadDocument(type, label),
                icon: _uploadingType == type
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.upload_file_outlined),
                label: const Text('Upload dokumen'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _productCard(
    BuildContext context,
    stock_models.StockPurchaseDetailModel detail,
  ) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              detail.productName,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              detail.productCode,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: MobileMetricPair(
                    label: 'Dipesan',
                    value: formatMobileQuantity(detail.quantity),
                  ),
                ),
                Expanded(
                  child: MobileMetricPair(
                    label: 'Diterima',
                    value: formatMobileQuantity(detail.receivedQuantity),
                  ),
                ),
                Expanded(
                  child: MobileMetricPair(
                    label: 'Sisa',
                    value: formatMobileQuantity(
                      detail.quantity - detail.receivedQuantity,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: AppSpacing.lg),
            _field('Harga satuan', formatMobileCurrency(detail.unitPrice)),
            _field('Subtotal', formatMobileCurrency(detail.subtotal)),
          ],
        ),
      ),
    );
  }

  Widget _receiptCard(
    BuildContext context,
    stock_models.PurchaseReceiptModel receipt,
  ) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          context.push('/purchase-receipts/${receipt.id}');
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      receipt.code,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      formatMobileDate(receipt.date),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      receipt.note ?? 'Tidak ada catatan',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  String _purchaseLabel(String value) =>
      const {
        'draft': 'Draft',
        'dipesan': 'Dipesan',
        'dibatalkan': 'Dibatalkan',
      }[value] ??
      value;

  String _paymentLabel(String value) =>
      const {'belum_lunas': 'Belum Lunas', 'lunas': 'Lunas'}[value] ?? value;

  String _receiptLabel(String value) =>
      const {
        'belum_diterima': 'Belum Diterima',
        'diterima_sebagian': 'Diterima Sebagian',
        'selesai_diterima': 'Selesai Diterima',
      }[value] ??
      value;

  String _paymentMethodLabel(String value) =>
      const {'tunai': 'Tunai', 'transfer': 'Transfer'}[value] ?? value;

  String _requestStatusLabel(String? value) =>
      const {
        'pending': 'Pending',
        'disetujui': 'Disetujui',
        'ditolak': 'Ditolak',
      }[value] ??
      value ??
      '—';

  Color _purchaseColor(String value) => switch (value) {
    'draft' => Colors.grey,
    'dipesan' => Colors.blue,
    'dibatalkan' => Colors.red,
    _ => Colors.grey,
  };

  Color _paymentColor(String value) => switch (value) {
    'lunas' => Colors.green,
    'belum_lunas' => Colors.orange,
    _ => Colors.grey,
  };

  Color _receiptColor(String value) => switch (value) {
    'selesai_diterima' => Colors.green,
    'diterima_sebagian' => Colors.orange,
    'belum_diterima' => Colors.grey,
    _ => Colors.grey,
  };

  Widget _actions(
    BuildContext context, {
    required bool draft,
    required bool canReceive,
    required bool canPay,
    required bool canCancel,
    required bool canEdit,
  }) {
    final actions = <Widget>[];

    if (canEdit) {
      actions.add(
        OutlinedButton.icon(
          onPressed: _busy
              ? null
              : () => context.push('/stock-purchases/${purchase.id}/edit'),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit Draft'),
        ),
      );
    }

    if (_admin && draft) {
      actions.add(
        FilledButton.icon(
          onPressed: _busy ? null : _confirm,
          icon: const Icon(Icons.check),
          label: const Text('Konfirmasi Pesanan'),
        ),
      );
    }

    if (canReceive) {
      actions.add(
        FilledButton.icon(
          onPressed: _busy ? null : _receive,
          icon: const Icon(Icons.inventory_2_outlined),
          label: const Text('Catat Penerimaan'),
        ),
      );
    }

    if (canPay) {
      actions.add(
        OutlinedButton(
          onPressed: _busy ? null : _pay,
          child: const Text('Bayar / Lunasi'),
        ),
      );
    }

    if (canCancel) {
      actions.add(
        OutlinedButton(
          onPressed: _busy ? null : _cancel,
          child: const Text('Batalkan'),
        ),
      );
    }

    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return _section(
      context,
      'Tindakan transaksi',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final action in actions)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: action,
            ),
        ],
      ),
    );
  }
}

class _ReceiptForm extends StatefulWidget {
  const _ReceiptForm({required this.purchase});

  final stock_models.StockPurchaseModel purchase;

  @override
  State<_ReceiptForm> createState() => _ReceiptFormState();
}

class _ReceiptFormState extends State<_ReceiptForm> {
  final _values = <int, TextEditingController>{};

  @override
  void initState() {
    super.initState();

    for (final detail in widget.purchase.details.where(
      (detail) => detail.quantity > detail.receivedQuantity,
    )) {
      _values[detail.id] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final controller in _values.values) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              'Catat Penerimaan',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            for (final detail in widget.purchase.details.where(
              (detail) => _values.containsKey(detail.id),
            )) ...[
              Text(
                '${detail.productName}\n'
                'Sisa: ${detail.quantity - detail.receivedQuantity}',
              ),
              TextField(
                controller: _values[detail.id],
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Jumlah diterima'),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            FilledButton(
              onPressed: () {
                final result = <Map<String, int>>[];

                for (final entry in _values.entries) {
                  final value = int.tryParse(entry.value.text);

                  if (value == null || value < 1) return;

                  result.add({
                    'id_detail_pembelian_stok': entry.key,
                    'jumlah': value,
                  });
                }

                Navigator.pop(context, result);
              },
              child: const Text('Simpan Penerimaan'),
            ),
          ],
        ),
      ),
    );
  }
}
