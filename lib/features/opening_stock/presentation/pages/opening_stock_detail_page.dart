import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/confirmation_dialog.dart';
import 'package:powergym_mobile/widgets/status_badge.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/opening_stock/data/models/opening_stock_models.dart';
import 'package:powergym_mobile/features/opening_stock/presentation/viewmodels/opening_stock_providers.dart';

class OpeningStockDetailPage extends ConsumerWidget {
  const OpeningStockDetailPage({required this.id, super.key});
  final int id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(openingStockDetailProvider(id));
    return async.when(
      loading: () => const LoadingState(),
      error: (error, _) => ErrorState(
        message: error is AppException
            ? error.userMessage
            : 'Detail stok awal tidak dapat dimuat.',
        onRetry: () => ref.invalidate(openingStockDetailProvider(id)),
      ),
      data: (item) => _Content(item: item),
    );
  }
}

class _Content extends ConsumerStatefulWidget {
  const _Content({required this.item});
  final OpeningStockModel item;
  @override
  ConsumerState<_Content> createState() => _ContentState();
}

class _ContentState extends ConsumerState<_Content> {
  bool _busy = false;
  OpeningStockModel get item => widget.item;
  bool get _admin => ref.watch(authControllerProvider).user?.isAdmin == true;

  void _refresh({String? message}) {
    ref.invalidate(openingStockDetailProvider(item.id));
    ref.invalidate(openingStockListProvider);
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _post() async {
    if (_busy || !_admin || item.status != 'draft') return;
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Posting stok awal?',
      message: 'Posting akan menambah stok operasional, mengaktifkan batch FIFO, dan tidak dapat dibatalkan.',
      confirmLabel: 'Posting',
      destructive: true,
    );
    if (!confirmed || !mounted || _busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(openingStockRepositoryProvider).post(item.id);
      _refresh(message: 'Stok awal berhasil diposting.');
    } catch (error) {
      if (mounted) {
        _refresh();
        _showError(error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    if (_busy || !_admin || item.status != 'draft') return;
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Hapus draft?',
      message: 'Draft akan dihapus dan tidak memengaruhi stok operasional.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!confirmed || !mounted || _busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(openingStockRepositoryProvider).delete(item.id);
      if (mounted) {
        ref.invalidate(openingStockListProvider);
        context.pop(true);
      }
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(Object error) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        error is AppException
            ? error.userMessage
            : 'Tindakan tidak dapat diselesaikan.',
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final draft = item.status == 'draft';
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
          'Identitas dokumen',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.code,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.xs),
              _statusBadge(item.status),
              const Divider(height: AppSpacing.lg),
              _field('Tanggal pencatatan', formatMobileDate(item.date)),
              _field('Pembuat', item.userName ?? '—'),
              _field('Catatan', item.note.trim().isEmpty ? '—' : item.note),
            ],
          ),
        ),
        _section(
          context,
          'Ringkasan stok awal',
          Row(
            children: [
              Expanded(
                child: _summary('Jenis produk', '${item.details.length}'),
              ),
              Expanded(
                child: _summary(
                  'Total nilai',
                  formatMobileCurrency(item.total),
                ),
              ),
            ],
          ),
        ),
        _section(
          context,
          'Rincian produk',
          Column(
            children: item.details.map(_detailCard).toList(growable: false),
          ),
        ),
        if (_admin && draft)
          _section(
            context,
            'Tindakan',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () async {
                          final result = await context.push(
                            '/opening-stock/${item.id}/edit',
                            extra: item,
                          );
                          if (result == true && mounted) _refresh();
                        },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Draft'),
                ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.icon(
                  onPressed: _busy ? null : _post,
                  icon: const Icon(Icons.publish_outlined),
                  label: Text(_busy ? 'Memproses...' : 'Posting Stok Awal'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _delete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus Draft'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _detailCard(OpeningStockDetailModel detail) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            detail.product?.name ?? 'Produk #${detail.productId}',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (detail.product != null)
            Text(
              detail.product!.code,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          const Divider(height: AppSpacing.lg),
          _field('Kuantitas', formatMobileQuantity(detail.quantity)),
          _field(
            'Harga perolehan satuan',
            formatMobileCurrency(detail.unitCost),
          ),
          _field('Subtotal', formatMobileCurrency(detail.subtotal)),
          _field('Sisa batch FIFO', formatMobileQuantity(detail.remaining)),
        ],
      ),
    ),
  );
  Widget _section(BuildContext context, String title, Widget child) => Card(
    margin: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    ),
  );
  Widget _field(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(child: Text(value, textAlign: TextAlign.right)),
      ],
    ),
  );
  Widget _summary(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelSmall),
      const SizedBox(height: 2),
      Text(
        value,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
    ],
  );
  Widget _statusBadge(String status) => StatusBadge(
    label: status == 'posted' ? 'Posted' : 'Draft',
    color: status == 'posted' ? AppColors.success : AppColors.warning,
  );
}
