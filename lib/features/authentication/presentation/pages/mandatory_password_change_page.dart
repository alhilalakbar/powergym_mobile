import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';

class MandatoryPasswordChangePage extends ConsumerStatefulWidget {
  const MandatoryPasswordChangePage({super.key});
  @override
  ConsumerState<MandatoryPasswordChangePage> createState() =>
      _MandatoryPasswordChangePageState();
}

class _MandatoryPasswordChangePageState
    extends ConsumerState<MandatoryPasswordChangePage> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _showPassword = false, _showConfirmation = false, _saving = false;
  String? _error;
  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_password.text.length < 8) {
      setState(() => _error = 'Password baru minimal 8 karakter.');
      return;
    }
    if (_password.text != _confirmation.text) {
      setState(() => _error = 'Konfirmasi password tidak sama.');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    final result = await ref
        .read(authControllerProvider.notifier)
        .changeOwnPassword(password: _password.text);
    if (!mounted) return;
    if (result != null)
      setState(() {
        _saving = false;
        _error = result is AppException
            ? result.userMessage
            : 'Password gagal diubah.';
      });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.lock_reset, size: 64, color: AppColors.primary),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Wajib Ganti Password',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text('Buat password baru sebelum melanjutkan ke aplikasi.'),
              const SizedBox(height: AppSpacing.lg),
              _field(
                _password,
                'Password Baru',
                _showPassword,
                () => setState(() => _showPassword = !_showPassword),
              ),
              const SizedBox(height: AppSpacing.md),
              _field(
                _confirmation,
                'Konfirmasi Password Baru',
                _showConfirmation,
                () => setState(() => _showConfirmation = !_showConfirmation),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Minimal 8 karakter.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(_error!, style: const TextStyle(color: AppColors.error)),
              ],
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(_saving ? 'Memproses...' : 'Ganti Password'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label,
    bool visible,
    VoidCallback toggle,
  ) => TextField(
    controller: controller,
    enabled: !_saving,
    obscureText: !visible,
    decoration: InputDecoration(
      labelText: label,
      suffixIcon: IconButton(
        onPressed: _saving ? null : toggle,
        icon: Icon(
          visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        ),
      ),
    ),
  );
}
