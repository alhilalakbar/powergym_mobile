import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_fields.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/products/data/models/product_model.dart';
import 'package:powergym_mobile/features/products/data/payloads/product_payload.dart';
import 'package:powergym_mobile/features/categories/data/models/category_model.dart';
import 'package:powergym_mobile/features/categories/presentation/viewmodels/category_providers.dart';
import 'package:powergym_mobile/features/products/presentation/viewmodels/product_providers.dart';

class ProductFormPage extends ConsumerStatefulWidget {
  const ProductFormPage({super.key, this.product, this.productId});
  final ProductModel? product;
  final int? productId;
  @override
  ConsumerState<ProductFormPage> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<ProductFormPage> {
  late final TextEditingController name, price, minimum;
  ProductModel? loaded;
  bool hydrated = false;
  int? categoryId;
  String status = 'aktif', error = '';
  bool saving = false;
  @override
  void initState() {
    super.initState();
    final p = widget.product;
    name = TextEditingController(text: p?.name);
    price = TextEditingController(text: p?.price);
    minimum = TextEditingController(text: p == null ? '' : '${p.minimumStock}');
    categoryId = p?.categoryId;
    status = p?.status ?? 'aktif';
  }

  @override
  void dispose() {
    name.dispose();
    price.dispose();
    minimum.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final h = double.tryParse(price.text), m = int.tryParse(minimum.text);
    if (name.text.trim().isEmpty ||
        categoryId == null ||
        h == null ||
        h < 0 ||
        m == null ||
        m < 0) {
      setState(
        () => error = 'Kategori, nama, harga, dan stok minimum wajib valid.',
      );
      return;
    }
    setState(() => saving = true);
    try {
      final current = widget.product ?? loaded;
      final p = ProductPayload(
        categoryId: categoryId!,
        name: name.text.trim(),
        price: h,
        minimumStock: m,
        status: status,
      );
      final r = ref.read(productRepositoryProvider);
      if (current == null) {
        await r.createProduct(p);
      } else {
        await r.updateProduct(current.id, p);
        ref.invalidate(productDetailProvider(current.id));
      }
      ref.invalidate(productListProvider);
      ref.invalidate(productDetailProvider);
      if (mounted) context.pop(true);
    } catch (e) {
      if (mounted)
        setState(() {
          saving = false;
          error = e is AppException ? e.userMessage : 'Produk gagal disimpan.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(activeCategoryProvider);
    if (widget.product == null && widget.productId != null) {
      final a = ref.watch(productDetailProvider(widget.productId!));
      return a.when(
        loading: () => const Scaffold(body: LoadingState()),
        error: (e, _) => Scaffold(body: ErrorState(message: e.toString())),
        data: (x) {
          _hydrate(x);
          return form(context, cats);
        },
      );
    }
    return form(context, cats);
  }

  void _hydrate(ProductModel x) {
    if (hydrated) return;
    hydrated = true;
    loaded = x;
    name.text = x.name;
    price.text = x.price;
    minimum.text = '${x.minimumStock}';
    categoryId = x.categoryId;
    status = x.status;
  }

  Widget form(BuildContext context, AsyncValue<dynamic> async) => async.when(
    loading: () => const Scaffold(body: LoadingState()),
    error: (e, _) => Scaffold(body: ErrorState(message: e.toString())),
    data: (result) {
      final categories = (result as dynamic).items as List<CategoryModel>;
      if (categories.isEmpty)
        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const EmptyState(
                message: 'Kategori aktif belum tersedia. Tambahkan kategori aktif terlebih dahulu.',
              ),
              FilledButton(onPressed: null, child: const Text('Simpan')),
            ],
          ),
        );
      return Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            DropdownButtonFormField<int>(
              initialValue: categories.any((c) => c.id == categoryId)
                  ? categoryId
                  : null,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [
                for (final c in categories)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: saving ? null : (v) => setState(() => categoryId = v),
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: name,
              label: 'Nama produk',
              enabled: !saving,
              errorText: error.isEmpty ? null : error,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: price,
              label: 'Harga',
              enabled: !saving,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: minimum,
              label: 'Stok minimum',
              enabled: !saving,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            const SizedBox(height: 8),
            Text(
              'Stok saat ini dikelola oleh backend/inventory.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: saving ? null : save,
              child: Text(saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      );
    },
  );
}
