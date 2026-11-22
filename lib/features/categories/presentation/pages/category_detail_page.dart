import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/confirmation_dialog.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/categories/presentation/viewmodels/category_providers.dart';

class CategoryDetailPage extends ConsumerWidget {
  const CategoryDetailPage({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = categoryDetailProvider(id);

    return Scaffold(
      body: ref
          .watch(provider)
          .when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : error.toString(),
              onRetry: () => ref.invalidate(provider),
            ),
            data: (category) => ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                FilledButton(
                  onPressed: () async {
                    final changed = await context.push(
                      '/categories/$id/edit',
                      extra: category,
                    );

                    if (changed == true && context.mounted) {
                      ref.invalidate(categoryDetailProvider(id));
                      ref.invalidate(categoryListProvider);
                    }
                  },
                  child: const Text('Edit'),
                ),

                if (category.status == 'aktif' && _canDeactivate(ref)) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () => _deactivate(context, ref, category.id),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus Kategori'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
    );
  }

  bool _canDeactivate(WidgetRef ref) {
    final role = ref.read(authControllerProvider).user?.roleName;
    return role == 'Owner' || role == 'Admin';
  }

  Future<void> _deactivate(
    BuildContext context,
    WidgetRef ref,
    int categoryId,
  ) async {
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Hapus kategori?',
      message: 'Kategori akan dihapus dari daftar operasional dan dipindahkan ke Recycle Bin. Data masih dapat dipulihkan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );

    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(categoryRepositoryProvider).deactivateCategory(categoryId);

      ref.invalidate(categoryDetailProvider(categoryId));
      ref.invalidate(categoryListProvider);
      ref.invalidate(productCategoryListProvider);
      ref.invalidate(activeCategoryProvider);

      if (!context.mounted) return;

      context.pop();
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is AppException
                ? error.userMessage
                : 'Kategori gagal dinonaktifkan.',
          ),
        ),
      );
    }
  }
}
