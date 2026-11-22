import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_button.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/confirmation_dialog.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/suppliers/presentation/viewmodels/supplier_providers.dart';

class SupplierDetailPage extends ConsumerWidget {
  const SupplierDetailPage({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = supplierDetailProvider(id);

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
            data: (supplier) => ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        supplier.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _detailItem(context, 'Kode Supplier', supplier.code),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _detailItem(context, 'Telepon', supplier.phone ?? '-'),
                      const SizedBox(height: AppSpacing.sm),
                      _addressDetailItem(
                        context,
                        'Alamat',
                        supplier.address ?? '-',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                PrimaryActionButton(
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  onPressed: () async {
                    final changed = await context.push(
                      '/suppliers/$id/edit',
                      extra: supplier,
                    );

                    if (changed == true && context.mounted) {
                      ref.invalidate(supplierDetailProvider(id));
                      ref.invalidate(supplierListProvider);
                    }
                  },
                ),

                if (supplier.status == 'aktif' && _canDeactivate(ref)) ...[
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryActionButton(
                    label: 'Hapus',
                    icon: Icons.delete_outline,
                    onPressed: () => _deactivate(context, ref, supplier.id),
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

  Widget _addressDetailItem(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          softWrap: true,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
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
    int supplierId,
  ) async {
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Hapus supplier?',
      message: 'Supplier akan dihapus dari daftar operasional dan dipindahkan ke Recycle Bin. Data masih dapat dipulihkan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );

    if (!confirmed || !context.mounted) {
      return;
    }

    try {
      await ref.read(supplierRepositoryProvider).deactivateSupplier(supplierId);

      ref.invalidate(supplierDetailProvider(supplierId));
      ref.invalidate(supplierListProvider);

      if (!context.mounted) {
        return;
      }

      context.pop();
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is AppException
                ? error.userMessage
                : 'Supplier gagal dinonaktifkan.',
          ),
        ),
      );
    }
  }
}
