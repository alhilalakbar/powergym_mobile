import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/app_button.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/confirmation_dialog.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/products/presentation/viewmodels/product_providers.dart';

class ProductDetailPage extends ConsumerWidget {
  const ProductDetailPage({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = productDetailProvider(id);

    return Scaffold(
      body: ref
          .watch(provider)
          .when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Produk tidak ditemukan.',
              onRetry: () => ref.invalidate(provider),
            ),
            data: (product) => ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _detailItem(context, 'Kode Produk', product.code),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _detailItem(
                        context,
                        'Kategori Produk',
                        product.categoryName ?? '-',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _detailItem(
                        context,
                        'Harga',
                        formatMobileCurrency(product.price),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _detailItem(
                        context,
                        'Stok Tersedia',
                        '${formatMobileQuantity(product.stock)} unit',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _detailItem(
                        context,
                        'Stok Minimum',
                        '${formatMobileQuantity(product.minimumStock)} unit',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                PrimaryActionButton(
                  label: 'Edit',
                  onPressed: () async {
                    final saved = await context.push<bool>(
                      '/products/$id/edit',
                      extra: product,
                    );

                    if (saved == true && context.mounted) {
                      ref.invalidate(productDetailProvider(id));
                      ref.invalidate(productListProvider);
                    }
                  },
                ),

                if (product.status == 'aktif' && _canDeactivate(ref)) ...[
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryActionButton(
                    label: 'Hapus',
                    icon: Icons.delete_outline,
                    onPressed: () => _deactivate(context, ref, product.id),
                  ),
                ],
              ],
            ),
          ),
    );
  }

  Widget _detailItem(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    final labelWidget = Text(
      label,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w500,
      ),
    );
    final valueWidget = Text(
      value,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w500,
        height: 1.4,
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: labelWidget),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Align(alignment: Alignment.centerRight, child: valueWidget),
        ),
      ],
    );
  }

  bool _canDeactivate(WidgetRef ref) {
    final role = ref.read(authControllerProvider).user?.roleName;

    return role == 'Owner' || role == 'Admin';
  }

  Future<void> _deactivate(
    BuildContext context,
    WidgetRef ref,
    int productId,
  ) async {
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Hapus produk?',
      message:
          'Produk akan dihapus dari daftar operasional dan dipindahkan '
          'ke Recycle Bin. Data masih dapat dipulihkan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );

    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(productRepositoryProvider).deactivateProduct(productId);

      ref.invalidate(productDetailProvider(productId));
      ref.invalidate(productListProvider);
      ref.invalidate(cashierProductListProvider);

      if (!context.mounted) return;

      context.pop();
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is AppException
                ? error.userMessage
                : 'Produk gagal dinonaktifkan.',
          ),
        ),
      );
    }
  }
}
