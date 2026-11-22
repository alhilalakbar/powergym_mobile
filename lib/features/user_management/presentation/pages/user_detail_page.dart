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
import 'package:powergym_mobile/features/user_management/data/models/user_management_models.dart';
import 'package:powergym_mobile/features/user_management/presentation/viewmodels/user_management_providers.dart';

class UserDetailPage extends ConsumerWidget {
  const UserDetailPage({required this.id, super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(userDetailProvider(id));
    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => const LoadingState(),
          error: (error, _) => ErrorState(
            message: error is AppException
                ? error.userMessage
                : 'Pengguna tidak dapat dimuat.',
            onRetry: () => ref.invalidate(userDetailProvider(id)),
          ),
          data: (user) => ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Username'),
                      subtitle: Text(user.username),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Email'),
                      subtitle: Text(user.email ?? '-'),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Role'),
                      subtitle: Text(user.role.name),
                    ),
                    if (user.mustChangePassword)
                      const ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('Status password'),
                        subtitle: Text('Wajib ganti password'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_canEdit(ref, user)) ...[
                PrimaryActionButton(
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  onPressed: () => _edit(context, ref, user),
                ),
                if (_canResetPassword(ref, user))
                  const SizedBox(height: AppSpacing.sm),
              ],
              if (_canResetPassword(ref, user))
                PrimaryActionButton(
                  label: 'Reset Password',
                  icon: Icons.lock_reset_outlined,
                  onPressed: () => _resetPassword(context, ref, user),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _canEdit(WidgetRef ref, UserModel user) {
    final isOwner = ref.read(authControllerProvider).user?.isOwner == true;
    return isOwner || user.role.name != 'Owner';
  }

  bool _canResetPassword(WidgetRef ref, UserModel user) {
    final isOwner = ref.read(authControllerProvider).user?.isOwner == true;
    return isOwner && ['Admin', 'Kasir'].contains(user.role.name);
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
  ) async {
    final changed = await context.push('/users/${user.id}/edit', extra: user);
    if (changed == true && context.mounted) {
      ref.invalidate(userDetailProvider(id));
      ref.invalidate(userListProvider);
    }
  }

  Future<void> _resetPassword(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
  ) async {
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Reset password pengguna?',
      message: 'Password sementara hanya ditampilkan satu kali dan wajib disampaikan secara aman.',
      confirmLabel: 'Reset password',
    );
    if (!confirmed || !context.mounted) return;

    try {
      final result = await ref
          .read(userManagementRepositoryProvider)
          .resetPassword(user.id);
      if (!context.mounted) return;
      final temporaryPassword = result.temporaryPassword;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Password sementara berhasil dibuat'),
          content: SelectableText(
            'Sampaikan password berikut kepada pengguna secara aman:\n\n'
            '$temporaryPassword\n\n'
            'Password ini tidak akan ditampilkan lagi.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Selesai'),
            ),
          ],
        ),
      );
      ref.invalidate(userDetailProvider(id));
      ref.invalidate(userListProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is AppException
                  ? error.userMessage
                  : 'Reset password gagal.',
            ),
          ),
        );
      }
    }
  }
}
