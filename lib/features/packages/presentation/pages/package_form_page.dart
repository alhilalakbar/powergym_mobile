import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_fields.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/packages/data/models/membership_package_model.dart';
import 'package:powergym_mobile/features/packages/data/payloads/membership_package_payload.dart';
import 'package:powergym_mobile/features/packages/presentation/viewmodels/membership_package_providers.dart';

class PackageFormPage extends ConsumerStatefulWidget {
  const PackageFormPage({super.key, this.package, this.packageId});
  final MembershipPackageModel? package;
  final int? packageId;
  @override
  ConsumerState<PackageFormPage> createState() => _PackageFormState();
}

class _PackageFormState extends ConsumerState<PackageFormPage> {
  late final TextEditingController name, duration, price;
  MembershipPackageModel? loaded;
  bool hydrated = false;
  String status = 'aktif', error = '';
  bool saving = false;
  @override
  void initState() {
    super.initState();
    final p = widget.package;
    name = TextEditingController(text: p?.name);
    duration = TextEditingController(text: p == null ? '' : '${p.duration}');
    price = TextEditingController(text: p?.price);
    status = p?.status ?? 'aktif';
  }

  @override
  void dispose() {
    name.dispose();
    duration.dispose();
    price.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final d = int.tryParse(duration.text);
    final h = double.tryParse(price.text);
    if (name.text.trim().isEmpty || d == null || d < 1 || h == null || h < 0) {
      setState(
        () => error = 'Nama, durasi minimal 1, dan harga valid wajib diisi.',
      );
      return;
    }
    setState(() => saving = true);
    try {
      final current = widget.package ?? loaded;
      final p = MembershipPackagePayload(
        name: name.text.trim(),
        duration: d,
        price: h,
        status: status,
      );
      final r = ref.read(membershipPackageRepositoryProvider);
      if (current == null) {
        await r.createMembershipPackage(p);
      } else {
        await r.updateMembershipPackage(current.id, p);
        ref.invalidate(packageDetailProvider(current.id));
      }
      ref.invalidate(packageListProvider);
      ref.invalidate(packageDetailProvider);
      if (mounted) context.pop(true);
    } catch (e) {
      if (mounted)
        setState(() {
          saving = false;
          error = e is AppException ? e.userMessage : 'Paket gagal disimpan.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.package == null && widget.packageId != null) {
      final a = ref.watch(packageDetailProvider(widget.packageId!));
      return a.when(
        loading: () => const Scaffold(body: LoadingState()),
        error: (e, _) => Scaffold(body: ErrorState(message: e.toString())),
        data: (x) {
          _hydrate(x);
          return form(context);
        },
      );
    }
    return form(context);
  }

  void _hydrate(MembershipPackageModel x) {
    if (hydrated) return;
    hydrated = true;
    loaded = x;
    name.text = x.name;
    duration.text = '${x.duration}';
    price.text = x.price;
    status = x.status;
  }

  Widget form(BuildContext context) => Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AppTextField(
          controller: name,
          label: 'Nama paket',
          enabled: !saving,
          errorText: error.isEmpty ? null : error,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: duration,
          label: 'Durasi (bulan)',
          enabled: !saving,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: price,
          label: 'Harga',
          enabled: !saving,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: saving ? null : save,
          child: Text(saving ? 'Menyimpan...' : 'Simpan'),
        ),
      ],
    ),
  );
}
