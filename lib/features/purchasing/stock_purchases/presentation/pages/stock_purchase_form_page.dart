import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/app_fields.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/suppliers/data/queries/supplier_query.dart';
import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/repositories/purchase_request_repository.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/models/purchase_request_models.dart';
import 'package:powergym_mobile/features/purchasing/stock_purchases/data/models/stock_purchase_models.dart';
import 'package:powergym_mobile/features/purchasing/stock_purchases/presentation/viewmodels/stock_purchase_providers.dart';

class StockPurchaseFormPage extends ConsumerStatefulWidget {
  const StockPurchaseFormPage({this.purchaseId, super.key});
  final int? purchaseId;
  @override
  ConsumerState<StockPurchaseFormPage> createState() =>
      _StockPurchaseFormPageState();
}

class _PurchaseRow {
  _PurchaseRow({required this.detail, int? quantity, String? price})
    : quantity = TextEditingController(text: '${quantity ?? detail.remaining}'),
      price = TextEditingController(text: price ?? '');
  final PurchaseRequestDetailModel detail;
  final TextEditingController quantity, price;
  void dispose() {
    quantity.dispose();
    price.dispose();
  }
}

class _StockPurchaseFormPageState extends ConsumerState<StockPurchaseFormPage> {
  PurchaseRequestModel? _request;
  SupplierSummaryModel? _supplier;
  String _paymentMethod = 'tunai';
  final _rows = <_PurchaseRow>[];
  bool _saving = false;
  String? _error;
  bool _conflict = false;
  bool _loadingExisting = false;
  bool get _editing => widget.purchaseId != null;
  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (_editing) Future<void>.microtask(_loadExisting);
  }

  Future<void> _loadExisting() async {
    setState(() {
      _loadingExisting = true;
      _conflict = false;
    });
    try {
      final purchase = await ref
          .read(stockPurchaseRepositoryProvider)
          .detail(widget.purchaseId!);
      final request = await PurchaseRequestRepository(
        ref.read(apiClientProvider),
      ).detail(purchase.requestId);
      for (final row in _rows) {
        row.dispose();
      }
      if (!mounted) return;
      setState(() {
        _request = request;
        _supplier = purchase.supplier;
        _paymentMethod = purchase.paymentMethod;
        _rows
          ..clear()
          ..addAll(
            purchase.details.map(
              (detail) => _PurchaseRow(
                detail: request.details.firstWhere(
                  (item) => item.productId == detail.productId,
                  orElse: () => PurchaseRequestDetailModel(
                    id: 0,
                    productId: detail.productId,
                    product: null,
                    requested: detail.quantity,
                    approved: null,
                    ordered: 0,
                    remaining: detail.quantity,
                    note: '',
                  ),
                ),
                quantity: detail.quantity,
                price: detail.unitPrice,
              ),
            ),
          );
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error is AppException
              ? error.userMessage
              : 'Draft pembelian tidak dapat dimuat.';
          _conflict = false;
        });
      }
    } finally {
      if (mounted) setState(() => _loadingExisting = false);
    }
  }

  Future<void> _chooseRequest() async {
    final request = await showModalBottomSheet<PurchaseRequestModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _RequestPicker(),
    );
    if (!mounted || request == null) return;
    for (final row in _rows) {
      row.dispose();
    }
    setState(() {
      _request = request;
      _rows.clear();
      _rows.addAll(
        request.details
            .where((detail) => detail.remaining > 0)
            .map((detail) => _PurchaseRow(detail: detail)),
      );
      _error = null;
    });
  }

  Future<void> _chooseSupplier() async {
    final supplier = await showModalBottomSheet<SupplierSummaryModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _SupplierPicker(),
    );
    if (mounted && supplier != null) setState(() => _supplier = supplier);
  }

  Future<void> _submit() async {
    if (_request == null || _supplier == null || _rows.isEmpty) {
      setState(
        () => _error =
            'Pilih permintaan approved, supplier, dan minimal satu detail.',
      );
      return;
    }
    final details = <StockPurchaseDetailInput>[];
    for (final row in _rows) {
      final quantity = int.tryParse(row.quantity.text);
      if (quantity == null ||
          quantity < 1 ||
          (!_editing && quantity > row.detail.remaining) ||
          row.price.text.trim().isEmpty) {
        setState(
          () => _error =
              'Jumlah harus berada dalam sisa kuota dan harga wajib diisi.',
        );
        return;
      }
      details.add(
        StockPurchaseDetailInput(
          productId: row.detail.productId,
          quantity: quantity,
          unitPrice: row.price.text.trim(),
        ),
      );
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final purchase = _editing
          ? await ref
                .read(stockPurchaseMutationProvider.notifier)
                .updatePurchase(
                  widget.purchaseId!,
                  supplierId: _supplier!.id,
                  paymentMethod: _paymentMethod,
                  details: details,
                )
          : await ref
                .read(stockPurchaseRepositoryProvider)
                .create(
                  requestId: _request!.id,
                  supplierId: _supplier!.id,
                  paymentMethod: _paymentMethod,
                  details: details,
                  idempotencyKey:
                      'mobile-purchase-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}',
                );
      if (mounted) context.pushReplacement('/stock-purchases/${purchase.id}');
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error is AppException
              ? error.userMessage
              : (_editing
                    ? 'Draft pembelian gagal diperbarui.'
                    : 'Pembelian stok gagal dibuat.');
          _conflict =
              _editing && error is AppException && error.statusCode == 409;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (_loadingExisting) const LoadingState(),
          if (!_loadingExisting || _error != null) ...[
            OutlinedButton.icon(
              onPressed: _saving || _editing ? null : _chooseRequest,
              icon: const Icon(Icons.request_quote_outlined),
              label: Text(_request?.code ?? 'Pilih permintaan approved'),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _saving ? null : _chooseSupplier,
              icon: const Icon(Icons.local_shipping_outlined),
              label: Text(_supplier?.name ?? 'Pilih supplier'),
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: _paymentMethod,
              decoration: const InputDecoration(labelText: 'Metode pembayaran'),
              items: const [
                DropdownMenuItem(value: 'tunai', child: Text('Tunai')),
                DropdownMenuItem(value: 'transfer', child: Text('Transfer')),
              ],
              onChanged: _saving
                  ? null
                  : (value) =>
                        setState(() => _paymentMethod = value ?? 'tunai'),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_rows.isEmpty)
              const EmptyState(
                message: 'Pilih permintaan untuk melihat kuota produk.',
              )
            else
              for (final row in _rows) _row(row),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (_conflict)
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _loadingExisting || _saving ? null : _loadExisting,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Muat Ulang Data'),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const CircularProgressIndicator()
                  : Text(
                      _editing ? 'Simpan Perubahan' : 'Simpan Draft Pembelian',
                    ),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _row(_PurchaseRow row) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            row.detail.product?.name ?? 'Produk #${row.detail.productId}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            '${row.detail.product?.code ?? '-'} · Sisa kuota ${row.detail.remaining}',
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: row.quantity,
            label: 'Jumlah beli',
            enabled: !_saving,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: row.price,
            label: 'Harga beli satuan',
            enabled: !_saving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
      ),
    ),
  );
}

class _RequestPicker extends ConsumerStatefulWidget {
  const _RequestPicker();
  @override
  ConsumerState<_RequestPicker> createState() => _RequestPickerState();
}

class _RequestPickerState extends ConsumerState<_RequestPicker> {
  int _page = 1;
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(approvedPurchaseRequestsProvider(_page));
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .75,
        child: state.when(
          loading: () => const LoadingState(),
          error: (error, _) => ErrorState(
            message: error is AppException
                ? error.userMessage
                : 'Permintaan tidak dapat dimuat.',
            onRetry: () =>
                ref.invalidate(approvedPurchaseRequestsProvider(_page)),
          ),
          data: (result) => ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              for (final request in result.items)
                ListTile(
                  title: Text(request.code),
                  subtitle: Text(
                    '${request.applicant ?? '-'} · ${request.details.length} detail',
                  ),
                  onTap: () => Navigator.pop(context, request),
                ),
              if (result.meta.lastPage > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: _page > 1
                          ? () => setState(() => _page--)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text('${result.meta.currentPage}/${result.meta.lastPage}'),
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
        ),
      ),
    );
  }
}

class _SupplierPicker extends ConsumerStatefulWidget {
  const _SupplierPicker();
  @override
  ConsumerState<_SupplierPicker> createState() => _SupplierPickerState();
}

class _SupplierPickerState extends ConsumerState<_SupplierPicker> {
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = SupplierQuery(search: _search.text, status: 'aktif');
    final state = ref.watch(activeSuppliersProvider(query));
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextField(
                controller: _search,
                decoration: const InputDecoration(labelText: 'Cari supplier'),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: state.when(
                loading: () => const LoadingState(),
                error: (error, _) => ErrorState(
                  message: error is AppException
                      ? error.userMessage
                      : 'Supplier tidak dapat dimuat.',
                  onRetry: () => ref.invalidate(activeSuppliersProvider(query)),
                ),
                data: (result) => ListView(
                  children: [
                    for (final supplier in result.items)
                      ListTile(
                        title: Text(supplier.name),
                        subtitle: Text(supplier.code),
                        onTap: () => Navigator.pop(
                          context,
                          SupplierSummaryModel(
                            id: supplier.id,
                            code: supplier.code,
                            name: supplier.name,
                            status: supplier.status,
                          ),
                        ),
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
