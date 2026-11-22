import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/confirmation_dialog.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/packages/presentation/viewmodels/membership_package_providers.dart';

class PackageDetailPage extends ConsumerWidget {
  const PackageDetailPage({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = packageDetailProvider(id);

    return Scaffold(
      body: ref
          .watch(provider)
          .when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Paket tidak ditemukan.',
              onRetry: () => ref.invalidate(provider),
            ),
            data: (package) => ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        package.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.md),

                      _detailItem(context, 'Kode Paket', package.code),
                      const SizedBox(height: AppSpacing.sm),

                      _detailItem(
                        context,
                        'Durasi',
                        '${package.duration} bulan',
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      _detailItem(
                        context,
                        'Harga',
                        formatMobileCurrency(package.price),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                FilledButton(
                  onPressed: () async {
                    final saved = await context.push<bool>(
                      '/memberships/$id/edit',
                      extra: package,
                    );

                    if (saved == true && context.mounted) {
                      ref.invalidate(packageDetailProvider(id));
                      ref.invalidate(packageListProvider);
                    }
                  },
                  child: const Text('Edit'),
                ),

                if (package.status == 'aktif' && _canDeactivate(ref)) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () => _deactivate(context, ref, package.id),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus Paket Membership'),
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
    int packageId,
  ) async {
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Hapus paket membership?',
      message: 'Paket membership akan dihapus dari daftar operasional dan dipindahkan ke Recycle Bin. Data masih dapat dipulihkan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );

    if (!confirmed || !context.mounted) return;

    try {
      await ref
          .read(membershipPackageRepositoryProvider)
          .deactivateMembershipPackage(packageId);

      ref.invalidate(packageDetailProvider(packageId));
      ref.invalidate(packageListProvider);

      if (!context.mounted) return;

      context.pop();
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is AppException
                ? error.userMessage
                : 'Paket membership gagal dinonaktifkan.',
          ),
        ),
      );
    }
  }
}

Widget _detailItem(BuildContext context, String label, String value) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label),
      Text(
        value,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ],
  );
}
