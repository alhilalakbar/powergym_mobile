import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/app_fields.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/user_management/data/models/user_management_models.dart';
import 'package:powergym_mobile/features/user_management/presentation/viewmodels/user_management_providers.dart';

class UserFormPage extends ConsumerStatefulWidget {
  const UserFormPage({super.key, this.user, this.userId});
  final UserModel? user;
  final int? userId;
  @override
  ConsumerState<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends ConsumerState<UserFormPage> {
  late final TextEditingController _name, _username, _email, _password;
  UserModel? _loaded;
  int? _roleId;
  bool _saving = false;
  String? _error;

  UserModel? get _effective => widget.user ?? _loaded;
  bool get _editing => _effective != null;
  bool get _owner => ref.watch(authControllerProvider).user?.isOwner == true;
  bool get _admin => ref.watch(authControllerProvider).user?.isAdmin == true;
  bool get _self =>
      _effective?.id == ref.watch(authControllerProvider).user?.idPengguna;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _name = TextEditingController(text: user?.fullName);
    _username = TextEditingController(text: user?.username);
    _email = TextEditingController(text: user?.email);
    _password = TextEditingController();
    _roleId = user?.roleId;
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty || _username.text.trim().isEmpty) {
      setState(() => _error = 'Nama lengkap dan username wajib diisi.');
      return;
    }
    if (!_editing && _password.text.length < 8) {
      setState(() => _error = 'Password minimal 8 karakter.');
      return;
    }
    if (!_editing && _roleId == null) {
      setState(() => _error = 'Role wajib dipilih.');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    final data = <String, dynamic>{
      'username': _username.text.trim(),
      'nama_lengkap': _name.text.trim(),
      'email': _email.text.trim().isEmpty ? null : _email.text.trim(),
      if (!_editing || (_owner && !_self)) 'id_role': _roleId,
      if (!_editing || _password.text.isNotEmpty) 'password': _password.text,
    };
    try {
      final repository = ref.read(userManagementRepositoryProvider);
      if (_editing) {
        await repository.updateUser(_effective!.id, data);
      } else {
        await repository.createUser(data);
      }
      if (mounted) {
        context.pop(true);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error is AppException
              ? error.userMessage
              : 'Pengguna gagal disimpan.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_editing && widget.userId != null) {
      final async = ref.watch(userDetailProvider(widget.userId!));
      return async.when(
        loading: () => const Scaffold(body: SafeArea(child: LoadingState())),
        error: (error, _) => Scaffold(
          body: SafeArea(
            child: ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Pengguna tidak dapat dimuat.',
            ),
          ),
        ),
        data: (user) {
          _loaded ??= user;
          _name.text = _name.text.isEmpty ? user.fullName : _name.text;
          _username.text = _username.text.isEmpty
              ? user.username
              : _username.text;
          _email.text = _email.text.isEmpty ? (user.email ?? '') : _email.text;
          _roleId ??= user.roleId;
          return _form(context);
        },
      );
    }
    return _form(context);
  }

  Widget _form(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppTextField(
            controller: _name,
            label: 'Nama Lengkap',
            enabled: !_saving,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _username,
            label: 'Username',
            enabled: !_saving,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _email,
            label: 'Email',
            enabled: !_saving,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<int>(
            initialValue: _roleId,
            decoration: const InputDecoration(labelText: 'Role'),
            items: userRoles
                .where((role) => _owner || role.id != 1 || role.id == _roleId)
                .map(
                  (role) =>
                      DropdownMenuItem(value: role.id, child: Text(role.name)),
                )
                .toList(),
            onChanged: _saving || (_editing && (_admin || (_owner && _self)))
                ? null
                : (value) => setState(() => _roleId = value),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _password,
            label: _editing ? 'Password Baru (opsional)' : 'Password',
            enabled: !_saving,
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const CircularProgressIndicator()
                : const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}
