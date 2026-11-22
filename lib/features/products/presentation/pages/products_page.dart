import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/app_list_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/products/data/models/product_model.dart';
import 'package:powergym_mobile/features/products/data/queries/product_query.dart';
import 'package:powergym_mobile/features/products/presentation/viewmodels/product_providers.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final search = TextEditingController();

  Timer? timer;
  int page = 1;
  String value = '';

  ProductQuery get query => ProductQuery(
        page: page,
        search: value,
        status: 'aktif',
      );

  @override
  void dispose() {
    timer?.cancel();
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(productListProvider(query));

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(productListProvider),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SizedBox(height: AppSpacing.sm),

          TextField(
            controller: search,
            decoration: const InputDecoration(
              labelText: 'Cari kode atau nama produk',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: _searchChanged,
          ),

          const SizedBox(height: 8),
          const SizedBox(height: 12),

          async.when(
            loading: () => const LoadingState(),
            error: (e, _) => ErrorState(
              message: e is AppException
                  ? e.userMessage
                  : 'Produk tidak dapat dimuat.',
              onRetry: () =>
                  ref.invalidate(productListProvider(query)),
            ),
            data: _list,
          ),
        ],
      ),
    );
  }

  void _searchChanged(String v) {
    timer?.cancel();

    timer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;

      setState(() {
        value = v.trim();
        page = 1;
      });
    });
  }

  Widget _list(PageResult<ProductModel> result) {
    if (result.items.isEmpty) {
      return EmptyState(
        message: value.isEmpty
            ? 'Belum ada produk.'
            : 'Produk tidak ditemukan.',
      );
    }

    return Column(
      children: [
        for (final p in result.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppListCard(
              onTap: () => context.push('/products/${p.id}'),
              leading: const Icon(
                Icons.inventory_2_outlined,
                color: AppColors.primary,
              ),
              title: Text(
                p.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(p.code),
                  Text(p.categoryName ?? '-'),
                ],
              ),
              content: Row(
                children: [
                  Expanded(
                    child: Text('Stok tersedia: ${p.stock}'),
                  ),
                  Expanded(
                    child: Text('Stok minimum: ${p.minimumStock}'),
                  ),
                ],
              ),
            ),
          ),

        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 8,
          children: [
            Text(
              'Halaman ${result.meta.currentPage} '
              'dari ${result.meta.lastPage}',
            ),
            Row(
              children: [
                IconButton(
                  onPressed: page > 1
                      ? () => setState(() => page--)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  onPressed: page < result.meta.lastPage
                      ? () => setState(() => page++)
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
