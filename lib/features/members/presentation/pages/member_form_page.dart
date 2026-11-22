import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_fields.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/members/data/models/member_models.dart';
import 'package:powergym_mobile/features/members/presentation/viewmodels/member_providers.dart';

class MemberFormPage extends ConsumerStatefulWidget {
  const MemberFormPage({super.key, this.member, this.memberId});
  final MemberModel? member;
  final int? memberId;
  @override
  ConsumerState<MemberFormPage> createState() => _MemberFormPageState();
}

class _MemberFormPageState extends ConsumerState<MemberFormPage> {
  late final TextEditingController _name;
  bool _saving = false;
  String? _error;
  MemberModel? _loadedMember;
  MemberModel? get _effectiveMember => widget.member ?? _loadedMember;
  bool get _editing => _effectiveMember != null;
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.member?.name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Nama member wajib diisi.');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repository = ref.read(memberRepositoryProvider);
      if (_editing) {
        await repository.updateMember(_effectiveMember!.id, _name.text.trim());
      } else {
        await repository.createMember(_name.text.trim());
      }
      if (mounted) context.pop(true);
    } catch (error) {
      if (mounted)
        setState(() {
          _saving = false;
          _error = error is AppException
              ? error.userMessage
              : 'Member gagal disimpan.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.member == null && widget.memberId != null) {
      final async = ref.watch(memberDetailProvider(widget.memberId!));
      return async.when(
        loading: () => const Scaffold(body: SafeArea(child: LoadingState())),
        error: (error, _) => Scaffold(
          body: SafeArea(
            child: ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Member tidak dapat dimuat.',
            ),
          ),
        ),
        data: (member) {
          _loadedMember ??= member;
          if (_name.text.isEmpty) _name.text = member.name;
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
          if (_editing)
            Text(
              'Kode: ${_effectiveMember!.code}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          if (_editing) const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _name,
            label: 'Nama Member',
            enabled: !_saving,
            errorText: _error,
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}
