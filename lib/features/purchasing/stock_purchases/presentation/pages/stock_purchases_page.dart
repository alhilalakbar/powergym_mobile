import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:powergym_mobile/widgets/transactions/transaction_card_header.dart';
import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/status_badge.dart';
import 'package:powergym_mobile/widgets/transactions/transaction_summary_card.dart';
import 'package:powergym_mobile/widgets/transactions/transaction_card_metadata.dart';
import 'package:powergym_mobile/widgets/transactions/transaction_card_metric.dart';
import 'package:powergym_mobile/features/purchasing/stock_purchases/presentation/viewmodels/stock_purchase_providers.dart';

class StockPurchasesPage extends ConsumerStatefulWidget {
  const StockPurchasesPage({super.key});

  @override
  ConsumerState<StockPurchasesPage> createState() => _StockPurchasesPageState();
}

class _StockPurchasesPageState extends ConsumerState<StockPurchasesPage> {
  final _search = TextEditingController();
  Timer? _debounce;

  int _page = 1;
  String _lifecycle = 'berjalan';
  String _searchValue = '';

  String? _purchaseStatus;
  String? _paymentStatus;
  String? _receiptStatus;

  StockPurchaseQuery get _query => StockPurchaseQuery(
    page: _page,
    lifecycle: _lifecycle,
    search: _searchValue,
    purchaseStatus: _purchaseStatus,
    paymentStatus: _paymentStatus,
    receiptStatus: _receiptStatus,
  );

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(stockPurchaseListProvider(_query));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(stockPurchaseListProvider(_query));
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _search,
            decoration: const InputDecoration(
              labelText: 'Cari kode pembelian',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: _onSearch,
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final item in const {
                  'berjalan': 'Berjalan',
                  'riwayat': 'Riwayat',
                  'semua': 'Semua',
                }.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item.value),
                      selected: _lifecycle == item.key,
                      onSelected: (_) => setState(() {
                        _lifecycle = item.key;
                        _page = 1;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _openAdvancedFilters,
            icon: const Icon(Icons.tune),
            label: Text(
              _activeFilterCount == 0
                  ? 'Filter'
                  : 'Filter ($_activeFilterCount)',
            ),
          ),
          if (_activeFilterCount > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            _activeFilterChips(),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Lunas belum tentu selesai: penerimaan barang dapat masih berjalan.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          async.when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Pembelian stok tidak dapat dimuat.',
              onRetry: () {
                ref.invalidate(stockPurchaseListProvider(_query));
              },
            ),
            data: _list,
          ),
        ],
      ),
    );
  }

  int get _activeFilterCount => [
    _purchaseStatus,
    _paymentStatus,
    _receiptStatus,
  ].where((value) => value != null).length;

  Widget _activeFilterChips() => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      if (_purchaseStatus != null)
        _chip(
          'Status: ${_purchaseLabel(_purchaseStatus!)}',
          () => _clearFilter('purchase'),
        ),
      if (_paymentStatus != null)
        _chip(
          'Bayar: ${_paymentLabel(_paymentStatus!)}',
          () => _clearFilter('payment'),
        ),
      if (_receiptStatus != null)
        _chip(
          'Terima: ${_receiptLabel(_receiptStatus!)}',
          () => _clearFilter('receipt'),
        ),
    ],
  );

  Widget _chip(String label, VoidCallback onDeleted) =>
      InputChip(label: Text(label), onDeleted: onDeleted);

  void _clearFilter(String type) => setState(() {
    if (type == 'purchase') _purchaseStatus = null;
    if (type == 'payment') _paymentStatus = null;
    if (type == 'receipt') _receiptStatus = null;
    _page = 1;
  });

  String _purchaseLabel(String value) =>
      const {
        'draft': 'Draft',
        'dipesan': 'Dipesan',
        'dibatalkan': 'Dibatalkan',
      }[value] ??
      value;

  Future<void> _openAdvancedFilters() async {
    String? purchase = _purchaseStatus;
    String? payment = _paymentStatus;
    String? receipt = _receiptStatus;

    final applied = await showModalBottomSheet<Object?>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              top: AppSpacing.md,
              bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Filter pembelian stok',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _sheetFilter('Status pembelian', purchase, const {
                    'draft': 'Draft',
                    'dipesan': 'Dipesan',
                    'dibatalkan': 'Dibatalkan',
                  }, (value) => setSheetState(() => purchase = value)),
                  const SizedBox(height: AppSpacing.sm),
                  _sheetFilter('Status pembayaran', payment, const {
                    'belum_lunas': 'Belum lunas',
                    'lunas': 'Lunas',
                  }, (value) => setSheetState(() => payment = value)),
                  const SizedBox(height: AppSpacing.sm),
                  _sheetFilter('Status penerimaan', receipt, const {
                    'belum_diterima': 'Belum diterima',
                    'diterima_sebagian': 'Diterima sebagian',
                    'selesai_diterima': 'Selesai diterima',
                  }, (value) => setSheetState(() => receipt = value)),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(sheetContext, 'reset');
                          },
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            Navigator.pop(sheetContext, true);
                          },
                          child: const Text('Terapkan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (!mounted || applied == null) return;

    setState(() {
      if (applied == 'reset') {
        _purchaseStatus = null;
        _paymentStatus = null;
        _receiptStatus = null;
      } else {
        _purchaseStatus = purchase;
        _paymentStatus = payment;
        _receiptStatus = receipt;
      }

      _page = 1;
    });
  }

  Widget _sheetFilter(
    String label,
    String? value,
    Map<String, String> items,
    ValueChanged<String?> onChanged,
  ) => DropdownButtonFormField<String?>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: [
      const DropdownMenuItem(value: null, child: Text('Semua')),
      ...items.entries.map(
        (entry) => DropdownMenuItem(value: entry.key, child: Text(entry.value)),
      ),
    ],
    onChanged: onChanged,
  );

  void _onSearch(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        setState(() {
          _searchValue = value.trim();
          _page = 1;
        });
      }
    });
  }

  Widget _list(PageResult<dynamic> result) {
    if (result.items.isEmpty) {
      final hasCriteria =
          _searchValue.isNotEmpty ||
          _activeFilterCount > 0 ||
          _lifecycle != 'semua';

      return EmptyState(
        message: hasCriteria
            ? 'Tidak ada pembelian stok yang sesuai dengan filter.'
            : 'Belum ada pembelian stok.',
      );
    }

    return Column(
      children: [
        for (final purchase in result.items) _purchaseCard(purchase),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text(
              'Halaman ${result.meta.currentPage} dari ${result.meta.lastPage}',
            ),
            Row(
              children: [
                IconButton(
                  onPressed: _page > 1 ? () => setState(() => _page--) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  onPressed: _page < result.meta.lastPage
                      ? () => setState(() => _page++)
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

  Widget _purchaseCard(dynamic purchase) {
    return TransactionSummaryCard(
      onTap: () => context.push('/stock-purchases/${purchase.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TransactionCardHeader(
            title: purchase.code,
            status: _purchaseLabel(purchase.purchaseStatus),
            statusColor: _purchaseColor(purchase.purchaseStatus),
            showChevron: false,
          ),
          const SizedBox(height: AppSpacing.sm),
          TransactionCardMetadata(
            icon: Icons.calendar_today_outlined,
            label: 'Tanggal',
            value: formatMobileDate(purchase.purchaseDate),
          ),
          TransactionCardMetadata(
            icon: Icons.store_outlined,
            label: 'Supplier',
            value: purchase.supplier?.name ?? '—',
          ),
          TransactionCardMetadata(
            icon: Icons.receipt_long_outlined,
            label: 'Permintaan',
            value: purchase.request?.code ?? '—',
          ),
          const SizedBox(height: AppSpacing.sm),
          TransactionCardMetric(
            label: 'Total Pembelian',
            value: formatMobileCurrency(purchase.total),
            valueColor: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _statusField(
                  'Pembayaran',
                  _paymentLabel(purchase.paymentStatus),
                  _paymentColor(purchase.paymentStatus),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _statusField(
                  'Penerimaan',
                  _receiptLabel(purchase.receiptStatus),
                  _receiptColor(purchase.receiptStatus),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Lihat detail  ›',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusField(String label, String value, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 4),
      StatusBadge(label: value, color: color),
    ],
  );

  String _paymentLabel(String value) =>
      const {'belum_lunas': 'Belum Lunas', 'lunas': 'Lunas'}[value] ?? value;

  String _receiptLabel(String value) =>
      const {
        'belum_diterima': 'Belum Diterima',
        'diterima_sebagian': 'Diterima Sebagian',
        'selesai_diterima': 'Selesai Diterima',
      }[value] ??
      value;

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
}
