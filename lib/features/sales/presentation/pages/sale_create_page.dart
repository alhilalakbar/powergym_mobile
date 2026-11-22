import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/products/data/models/product_model.dart';
import 'package:powergym_mobile/features/products/presentation/viewmodels/product_providers.dart';
import 'package:powergym_mobile/features/sales/presentation/viewmodels/sales_providers.dart';

class SaleCreatePage extends ConsumerStatefulWidget {
  const SaleCreatePage({super.key});
  @override
  ConsumerState<SaleCreatePage> createState() => _SaleCreatePageState();
}

class _SaleCreatePageState extends ConsumerState<SaleCreatePage> {
  final quantities = <int, int>{};
  final products = <int, ProductModel>{};
  String method = 'tunai';
  bool busy = false;
  Object? error;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        OutlinedButton.icon(
          onPressed: busy ? null : _pickProduct,
          icon: const Icon(Icons.add),
          label: const Text('Pilih Produk'),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (quantities.isEmpty)
          const EmptyState(message: 'Belum ada produk dipilih.')
        else
          ...quantities.keys.map(_row),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          initialValue: method,
          decoration: const InputDecoration(labelText: 'Metode pembayaran'),
          items: const [
            DropdownMenuItem(value: 'tunai', child: Text('Tunai')),
            DropdownMenuItem(value: 'qris', child: Text('QRIS')),
          ],
          onChanged: busy ? null : (v) => setState(() => method = v!),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              _message(error!),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          onPressed: busy || quantities.isEmpty ? null : _create,
          icon: busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save),
          label: Text(busy ? 'Membuat...' : 'Buat Penjualan Pending'),
        ),
      ],
    ),
  );
  Widget _row(int id) {
    final product = products[id]!;
    final quantity = quantities[id]!;
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Text('${product.name}\nStok tersedia: ${product.stock}'),
          ),
          IconButton(
            onPressed: busy || quantity <= 1
                ? null
                : () => setState(() => quantities[id] = quantity - 1),
            icon: const Icon(Icons.remove),
          ),
          Text('$quantity'),
          IconButton(
            onPressed: busy
                ? null
                : () => setState(() => quantities[id] = quantity + 1),
            icon: const Icon(Icons.add),
          ),
          IconButton(
            onPressed: busy
                ? null
                : () => setState(() {
                    quantities.remove(id);
                    products.remove(id);
                  }),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }

  Future<void> _pickProduct() async {
    final product = await showModalBottomSheet<ProductModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _ProductPicker(),
    );
    if (!mounted || product == null) return;
    setState(() {
      products[product.id] = product;
      quantities[product.id] = (quantities[product.id] ?? 0) + 1;
    });
  }

  Future<void> _create() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final sale = await ref
          .read(salesMutationProvider.notifier)
          .create(
            method: method,
            details: quantities.entries
                .map((e) => {'id_produk': e.key, 'jumlah': e.value})
                .toList(),
          );
      if (mounted) context.go('/sales/${sale.id}');
    } catch (e) {
      if (mounted) setState(() => error = e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}

class _ProductPicker extends ConsumerStatefulWidget {
  const _ProductPicker();
  @override
  ConsumerState<_ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends ConsumerState<_ProductPicker> {
  String search = '';
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cashierProductListProvider(search));
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextField(
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Cari produk'),
                onChanged: (value) => setState(() => search = value.trim()),
              ),
            ),
            Expanded(
              child: state.when(
                loading: () => const LoadingState(),
                error: (error, _) => ErrorState(message: _message(error)),
                data: (result) => ListView(
                  children: [
                    for (final product in result.items)
                      ListTile(
                        title: Text(product.name),
                        subtitle: Text(
                          '${product.code} · Stok ${product.stock}',
                        ),
                        onTap: product.stock > 0
                            ? () => Navigator.pop(context, product)
                            : null,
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

String _message(Object error) => error is AppException
    ? error.userMessage
    : 'Operasi penjualan tidak dapat diselesaikan.';
