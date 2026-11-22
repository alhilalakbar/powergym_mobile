import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/app_fields.dart';
import 'package:powergym_mobile/features/products/data/models/product_model.dart';
import 'package:powergym_mobile/features/products/data/queries/product_query.dart';
import 'package:powergym_mobile/features/products/presentation/viewmodels/product_providers.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/models/purchase_request_models.dart';
import 'package:powergym_mobile/features/purchasing/requests/presentation/viewmodels/purchase_request_providers.dart';

class PurchaseRequestFormPage extends ConsumerStatefulWidget {
  const PurchaseRequestFormPage({super.key, this.request});
  final PurchaseRequestModel? request;
  @override
  ConsumerState<PurchaseRequestFormPage> createState() =>
      _PurchaseRequestFormPageState();
}

class _RequestRow {
  _RequestRow({required this.product, String quantity = '', String note = ''})
    : quantity = TextEditingController(text: quantity),
      note = TextEditingController(text: note);

  final ProductModel product;
  final TextEditingController quantity, note;

  void dispose() {
    quantity.dispose();
    note.dispose();
  }
}

class _PurchaseRequestFormPageState
    extends ConsumerState<PurchaseRequestFormPage> {
  late final TextEditingController _reason, _note;
  final _rows = <_RequestRow>[];
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reason = TextEditingController(text: widget.request?.reason);
    _note = TextEditingController(text: widget.request?.note);
    for (final detail
        in widget.request?.details ?? const <PurchaseRequestDetailModel>[]) {
      final product = detail.product;
      if (product != null) {
        _rows.add(
          _RequestRow(
            product: product,
            quantity: '${detail.requested}',
            note: detail.note,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    _note.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _pickProduct() async {
    final selected = await showModalBottomSheet<ProductModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ProductPicker(
        excludedProductIds: _rows.map((row) => row.product.id).toSet(),
      ),
    );
    if (!mounted || selected == null) return;
    if (_rows.any((row) => row.product.id == selected.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk sudah ada dalam permintaan.')),
      );
      return;
    }
    setState(() {
      _rows.add(_RequestRow(product: selected, quantity: '1'));
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (_rows.isEmpty) {
      setState(() => _error = 'Tambahkan minimal satu produk.');
      return;
    }
    final ids = <int>{};
    final details = <Map<String, dynamic>>[];
    for (final row in _rows) {
      final quantity = int.tryParse(row.quantity.text);
      if (quantity == null || quantity < 1 || !ids.add(row.product.id)) {
        setState(
          () => _error =
              'Produk harus unik dan jumlah harus lebih besar dari nol.',
        );
        return;
      }
      details.add({
        'id_produk': row.product.id,
        'jumlah_diminta': quantity,
        'catatan': row.note.text.trim().isEmpty ? null : row.note.text.trim(),
      });
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repository = ref.read(purchaseRequestRepositoryProvider);
      final reason = _reason.text.trim().isEmpty ? null : _reason.text.trim();
      final note = _note.text.trim().isEmpty ? null : _note.text.trim();
      if (widget.request == null) {
        await repository.create(reason: reason, note: note, details: details);
      } else {
        await repository.update(
          widget.request!.id,
          reason: reason,
          note: note,
          details: details,
        );
      }
      if (mounted) context.pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error is AppException
              ? error.userMessage
              : 'Permintaan gagal disimpan.';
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
          AppTextField(controller: _reason, label: 'Alasan', enabled: !_saving),
          const SizedBox(height: AppSpacing.md),
          AppTextField(controller: _note, label: 'Catatan', enabled: !_saving),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickProduct,
            icon: const Icon(Icons.search),
            label: const Text('Pilih produk'),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_rows.isEmpty)
            const EmptyState(message: 'Belum ada produk dipilih.')
          else
            for (var i = 0; i < _rows.length; i++) _rowCard(_rows[i], i),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const CircularProgressIndicator()
                : const Text('Simpan'),
          ),
        ],
      ),
    ),
  );

  Widget _rowCard(_RequestRow row, int index) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            row.product.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(row.product.code, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              IconButton(
                tooltip: 'Kurangi jumlah',
                onPressed: _saving || _quantity(row) <= 1
                    ? null
                    : () => setState(
                        () => row.quantity.text = '${_quantity(row) - 1}',
                      ),
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: AppTextField(
                  controller: row.quantity,
                  label: 'Jumlah diminta',
                  enabled: !_saving,
                  keyboardType: TextInputType.number,
                ),
              ),
              IconButton(
                tooltip: 'Tambah jumlah',
                onPressed: _saving
                    ? null
                    : () => setState(
                        () => row.quantity.text = '${_quantity(row) + 1}',
                      ),
                icon: const Icon(Icons.add),
              ),
              IconButton(
                tooltip: 'Hapus produk',
                onPressed: _saving
                    ? null
                    : () => setState(() {
                        final removed = _rows.removeAt(index);
                        removed.dispose();
                      }),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          AppTextField(
            controller: row.note,
            label: 'Catatan detail (opsional)',
            enabled: !_saving,
          ),
        ],
      ),
    ),
  );

  int _quantity(_RequestRow row) => int.tryParse(row.quantity.text) ?? 0;
}

class _ProductPicker extends ConsumerStatefulWidget {
  const _ProductPicker({required this.excludedProductIds});
  final Set<int> excludedProductIds;
  @override
  ConsumerState<_ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends ConsumerState<_ProductPicker> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _value = '';
  int _page = 1;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ProductQuery(page: _page, search: _value, status: 'aktif');
    final state = ref.watch(productListProvider(query));
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .78,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextField(
                controller: _search,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Cari kode atau nama produk',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: _onSearch,
              ),
            ),
            Expanded(
              child: state.when(
                loading: () => const LoadingState(),
                error: (error, _) => ErrorState(
                  message: error is AppException
                      ? error.userMessage
                      : 'Produk tidak dapat dimuat.',
                  onRetry: () => ref.invalidate(productListProvider(query)),
                ),
                data: (result) => _results(result),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _value = value.trim();
        _page = 1;
      });
    });
  }

  Widget _results(PageResult<ProductModel> result) {
    if (result.items.isEmpty) {
      return EmptyState(
        message: _value.isEmpty
            ? 'Belum ada produk aktif.'
            : 'Produk tidak ditemukan.',
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      children: [
        for (final product in result.items)
          ListTile(
            title: Text(product.name),
            subtitle: Text(
              widget.excludedProductIds.contains(product.id)
                  ? '${product.code} · Sudah dipilih'
                  : product.code,
            ),
            enabled: !widget.excludedProductIds.contains(product.id),
            onTap: widget.excludedProductIds.contains(product.id)
                ? null
                : () => Navigator.pop(context, product),
          ),
        if (result.meta.lastPage > 1)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                'Halaman ${result.meta.currentPage} dari ${result.meta.lastPage}',
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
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
}
