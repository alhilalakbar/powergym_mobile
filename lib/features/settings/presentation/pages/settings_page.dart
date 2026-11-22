import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/widgets/app_button.dart';
import 'package:powergym_mobile/widgets/confirmation_dialog.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});
  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _username = TextEditingController(),
      _current = TextEditingController(),
      _password = TextEditingController(),
      _confirmation = TextEditingController();
  bool _showCurrent = false,
      _showPassword = false,
      _showConfirmation = false,
      _savingProfile = false,
      _changingPassword = false;
  String? _profileMessage, _passwordMessage;
  @override
  void dispose() {
    for (final c in [
      _name,
      _email,
      _username,
      _current,
      _password,
      _confirmation,
    ])
      c.dispose();
    super.dispose();
  }

  void _load(dynamic user) {
    if (_name.text.isEmpty) {
      _name.text = user.namaLengkap;
      _email.text = user.email ?? '';
      _username.text = user.username;
    }
  }

  Future<void> _saveProfile() async {
    if (_name.text.trim().isEmpty || _username.text.trim().isEmpty) {
      setState(
        () => _profileMessage = 'Nama lengkap dan username wajib diisi.',
      );
      return;
    }
    setState(() {
      _savingProfile = true;
      _profileMessage = null;
    });
    final result = await ref
        .read(authControllerProvider.notifier)
        .updateOwnProfile(
          name: _name.text.trim(),
          username: _username.text.trim(),
          email: _email.text.trim().isEmpty ? null : _email.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _savingProfile = false;
      _profileMessage = result is AppException
          ? result.userMessage
          : 'Profil berhasil diperbarui.';
    });
  }

  Future<void> _changePassword() async {
    if (_current.text.isEmpty) {
      setState(() => _passwordMessage = 'Password lama wajib diisi.');
      return;
    }
    if (_password.text.length < 8) {
      setState(() => _passwordMessage = 'Password baru minimal 8 karakter.');
      return;
    }
    if (_password.text != _confirmation.text) {
      setState(() => _passwordMessage = 'Konfirmasi password tidak sama.');
      return;
    }
    setState(() {
      _changingPassword = true;
      _passwordMessage = null;
    });
    final result = await ref
        .read(authControllerProvider.notifier)
        .changeOwnPassword(
          currentPassword: _current.text,
          password: _password.text,
        );
    if (!mounted) return;
    setState(() {
      _changingPassword = false;
      _passwordMessage = result is AppException
          ? result.userMessage
          : 'Password berhasil diubah. Silakan login kembali.';
    });
  }

  Future<void> _logout() async {
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Keluar dari Akun?',
      message: 'Apakah kamu yakin ingin keluar dari akun Power Gym?',
      confirmLabel: 'Keluar',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(authControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    if (user == null) return const Center(child: CircularProgressIndicator());
    _load(user);
    return ListView(
      key: const ValueKey('settings-scroll-view'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informasi Akun',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                _accountField('Nama Lengkap', user.namaLengkap),
                _accountField('Username', user.username),
                _accountField('Email', user.email ?? '—'),
                _accountField('Role', user.roleName),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: ListTile(
            leading: const Icon(Icons.print_outlined),
            title: const Text('Printer Thermal'),
            subtitle: const Text('Pilih dan uji printer Bluetooth ESC/POS'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/printer-settings'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _panel(context, 'Edit Profil', [
          _text(_name, 'Nama Lengkap'),
          _text(_email, 'Email'),
          _text(_username, 'Username'),
          InputDecorator(
            decoration: const InputDecoration(labelText: 'Role'),
            child: Text(user.roleName),
          ),
          if (_profileMessage != null) _message(_profileMessage!),
          FilledButton(
            onPressed: _savingProfile ? null : _saveProfile,
            child: Text(_savingProfile ? 'Menyimpan...' : 'Simpan Perubahan'),
          ),
        ]),
        const SizedBox(height: AppSpacing.md),
        _panel(context, 'Ganti Password', [
          _passwordField(
            _current,
            'Password Lama',
            _showCurrent,
            () => setState(() => _showCurrent = !_showCurrent),
          ),
          _passwordField(
            _password,
            'Password Baru',
            _showPassword,
            () => setState(() => _showPassword = !_showPassword),
          ),
          _passwordField(
            _confirmation,
            'Konfirmasi Password Baru',
            _showConfirmation,
            () => setState(() => _showConfirmation = !_showConfirmation),
          ),
          if (_passwordMessage != null) _message(_passwordMessage!),
          FilledButton(
            onPressed: _changingPassword ? null : _changePassword,
            child: Text(_changingPassword ? 'Memproses...' : 'Ganti Password'),
          ),
        ]),
        const SizedBox(height: AppSpacing.lg),
        SecondaryActionButton(
          label: 'Keluar dari Akun',
          icon: Icons.logout_outlined,
          onPressed: _logout,
        ),
      ],
    );
  }

  Widget _panel(BuildContext context, String title, List<Widget> children) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              ...children.map(
                (w) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: w,
                ),
              ),
            ],
          ),
        ),
      );
  Widget _text(TextEditingController c, String label) => TextField(
    controller: c,
    decoration: InputDecoration(labelText: label),
  );

  Widget _accountField(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(value, textAlign: TextAlign.end)),
      ],
    ),
  );
  Widget _passwordField(
    TextEditingController c,
    String label,
    bool visible,
    VoidCallback toggle,
  ) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: TextField(
      controller: c,
      obscureText: !visible,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          onPressed: toggle,
          icon: Icon(
            visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
        ),
      ),
    ),
  );
  Widget _message(String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Text(text, style: const TextStyle(color: AppColors.error)),
  );
}
