import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/products/data/models/product_model.dart';
import 'package:powergym_mobile/features/products/data/queries/product_query.dart';
import 'package:powergym_mobile/features/products/presentation/viewmodels/product_providers.dart';
import 'package:powergym_mobile/features/opening_stock/data/models/opening_stock_models.dart';
import 'package:powergym_mobile/features/opening_stock/presentation/viewmodels/opening_stock_providers.dart';

class OpeningStockFormPage extends ConsumerStatefulWidget {
  const OpeningStockFormPage({super.key, this.item, this.itemId});
  final OpeningStockModel? item;
  final int? itemId;
  @override
  ConsumerState<OpeningStockFormPage> createState() =>
      _OpeningStockFormPageState();
}

class _OpeningRow {
  _OpeningRow({this.product, int? quantity, String? cost})
    : quantity = TextEditingController(text: quantity?.toString() ?? ''),
      cost = TextEditingController(text: cost ?? '');
  ProductModel? product;
  final TextEditingController quantity, cost;
  void dispose() {
    quantity.dispose();
    cost.dispose();
  }
}

class _OpeningStockFormPageState extends ConsumerState<OpeningStockFormPage> {
  late final TextEditingController _note;
  final _rows = <_OpeningRow>[];
  bool _saving = false;
  String? _error;
  bool _hydrating = false;
  bool _loadedPosted = false;
  bool get _editable => widget.item?.status != 'posted' && !_loadedPosted;

  @override
  void initState() {
    super.initState();
    _note = TextEditingController(text: widget.item?.note ?? '');
    for (final detail
        in widget.item?.details ?? const <OpeningStockDetailModel>[]) {
      _rows.add(
        _OpeningRow(
          product: detail.product,
          quantity: detail.quantity,
          cost: detail.unitCost,
        ),
      );
    }
    if (widget.item == null && widget.itemId != null) _hydrate();
  }

  Future<void> _hydrate() async {
    setState(() => _hydrating = true);
    try {
      final item = await ref
          .read(openingStockRepositoryProvider)
          .detail(widget.itemId!);
      if (!mounted) {
        return;
      }
      _note.text = item.note;
      if (item.status == 'posted') {
        _loadedPosted = true;
        setState(() => _error = 'Dokumen Posted tidak dapat diedit.');
      }
      for (final detail in item.details) {
        _rows.add(
          _OpeningRow(
            product: detail.product,
            quantity: detail.quantity,
            cost: detail.unitCost,
          ),
        );
      }
      setState(() {});
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is AppException
              ? error.userMessage
              : 'Draft tidak dapat dimuat.',
        );
      }
    } finally {
      if (mounted) setState(() => _hydrating = false);
    }
  }

  @override
  void dispose() {
    _note.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _pickProduct(int index) async {
    final product = await showModalBottomSheet<ProductModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _ProductPicker(),
    );
    if (!mounted || product == null) return;
    if (_rows.any(
      (row) => row.product?.id == product.id && row != _rows[index],
    )) {
      setState(
        () => _error = 'Produk yang sama tidak boleh ditambahkan dua kali.',
      );
      return;
    }
    setState(() {
      _rows[index].product = product;
      _error = null;
    });
  }

  void _remove(int index) {
    final row = _rows.removeAt(index);
    row.dispose();
    setState(() {});
  }

  Future<void> _save() async {
    if (_saving || _hydrating || !_editable) return;
    if (_rows.isEmpty) {
      setState(() => _error = 'Tambahkan minimal satu produk.');
      return;
    }
    final details = <Map<String, dynamic>>[];
    final ids = <int>{};
    for (final row in _rows) {
      final product = row.product;
      final quantity = int.tryParse(row.quantity.text.trim());
      final cost = double.tryParse(row.cost.text.trim().replaceAll(',', '.'));
      if (product == null ||
          quantity == null ||
          quantity <= 0 ||
          cost == null ||
          cost < 0) {
        setState(
          () => _error =
              'Lengkapi produk, jumlah, dan harga perolehan dengan benar.',
        );
        return;
      }
      if (!ids.add(product.id)) {
        setState(
          () => _error = 'Produk yang sama tidak boleh ditambahkan dua kali.',
        );
        return;
      }
      details.add({
        'id_produk': product.id,
        'jumlah': quantity,
        'harga_perolehan_satuan': cost,
      });
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repository = ref.read(openingStockRepositoryProvider);
      if (widget.item == null && widget.itemId == null) {
        await repository.create(note: _note.text.trim(), details: details);
      } else {
        await repository.update(
          widget.item?.id ?? widget.itemId!,
          note: _note.text.trim(),
          details: details,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error is AppException
              ? error.userMessage
              : 'Draft tidak dapat disimpan.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (_hydrating) const LinearProgressIndicator(),
        if (!_editable)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Dokumen Posted bersifat terminal dan hanya dapat dilihat.',
            ),
          ),
        if (_hydrating) const LinearProgressIndicator(),
        TextField(
          controller: _note,
          maxLines: 2,
          enabled: !_saving && _editable,
          decoration: const InputDecoration(labelText: 'Catatan'),
        ),
        const SizedBox(height: AppSpacing.md),
        ..._rows.asMap().entries.map(
          (entry) => _rowCard(entry.key, entry.value),
        ),
        OutlinedButton.icon(
          onPressed: _saving
              ? null
              : () => setState(() => _rows.add(_OpeningRow())),
          icon: const Icon(Icons.add),
          label: const Text('Tambah produk'),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          onPressed: _saving || _hydrating || !_editable ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan Draft'),
        ),
      ],
    ),
  );

  Widget _rowCard(int index, _OpeningRow row) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  row.product?.name ?? 'Produk belum dipilih',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: _saving || !_editable ? null : () => _remove(index),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          OutlinedButton.icon(
            onPressed: _saving || !_editable ? null : () => _pickProduct(index),
            icon: const Icon(Icons.search),
            label: Text(
              row.product == null
                  ? 'Pilih produk aktif'
                  : '${row.product!.code} · Ganti produk',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: row.quantity,
                  enabled: !_saving && _editable,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Kuantitas'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: row.cost,
                  enabled: !_saving && _editable,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Harga per unit',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: row.quantity,
            builder: (_, _, _) => ValueListenableBuilder<TextEditingValue>(
              valueListenable: row.cost,
              builder: (_, _, _) {
                final q =
                    double.tryParse(row.quantity.text.replaceAll(',', '.')) ??
                    0;
                final c =
                    double.tryParse(row.cost.text.replaceAll(',', '.')) ?? 0;
                return Text(
                  'Subtotal: ${formatMobileCurrency(q * c)}',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodySmall,
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _ProductPicker extends ConsumerStatefulWidget {
  const _ProductPicker();
  @override
  ConsumerState<_ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends ConsumerState<_ProductPicker> {
  final _search = TextEditingController();
  String _value = '';
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(
      productListProvider(ProductQuery(search: _value, status: 'aktif')),
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .75,
          child: Column(
            children: [
              Text(
                'Pilih produk',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _search,
                autofocus: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  labelText: 'Cari kode atau nama produk',
                ),
                onChanged: (value) => setState(() => _value = value),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: async.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(
                    child: Text(
                      e is AppException
                          ? e.userMessage
                          : 'Produk tidak dapat dimuat.',
                    ),
                  ),
                  data: (page) => page.items.isEmpty
                      ? const Center(
                          child: Text('Produk aktif tidak ditemukan.'),
                        )
                      : ListView(
                          children: page.items
                              .map(
                                (product) => ListTile(
                                  title: Text(product.name),
                                  subtitle: Text(product.code),
                                  onTap: () => Navigator.pop(context, product),
                                ),
                              )
                              .toList(),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
