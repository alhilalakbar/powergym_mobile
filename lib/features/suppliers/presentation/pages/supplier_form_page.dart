import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_fields.dart';
import 'package:powergym_mobile/features/suppliers/data/models/supplier_model.dart';
import 'package:powergym_mobile/features/suppliers/data/payloads/supplier_payload.dart';
import 'package:powergym_mobile/features/suppliers/presentation/viewmodels/supplier_providers.dart';

class SupplierFormPage extends ConsumerStatefulWidget {
  const SupplierFormPage({super.key, this.supplier, this.supplierId});
  final SupplierModel? supplier;
  final int? supplierId;
  @override
  ConsumerState<SupplierFormPage> createState() => _SupplierFormState();
}

class _SupplierFormState extends ConsumerState<SupplierFormPage> {
  late final TextEditingController name, phone, address;
  SupplierModel? loaded;
  String status = 'aktif', error = '';
  bool saving = false;
  @override
  void initState() {
    super.initState();
    final s = widget.supplier;
    name = TextEditingController(text: s?.name);
    phone = TextEditingController(text: s?.phone);
    address = TextEditingController(text: s?.address);
    status = s?.status ?? 'aktif';
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (name.text.trim().isEmpty) {
      setState(() => error = 'Nama supplier wajib diisi.');
      return;
    }
    setState(() => saving = true);
    try {
      final current = widget.supplier ?? loaded;
      final p = SupplierPayload(
        name: name.text.trim(),
        phone: phone.text.trim().isEmpty ? null : phone.text.trim(),
        address: address.text.trim().isEmpty ? null : address.text.trim(),
        status: status,
      );
      final r = ref.read(supplierRepositoryProvider);
      if (current == null)
        await r.createSupplier(p);
      else
        await r.updateSupplier(current.id, p);
      if (mounted) context.pop(true);
    } catch (e) {
      if (mounted)
        setState(() {
          saving = false;
          error = e is AppException
              ? e.userMessage
              : 'Gagal menyimpan supplier.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.supplier == null && widget.supplierId != null) {
      final a = ref.watch(supplierDetailProvider(widget.supplierId!));
      return a.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text(e.toString()))),
        data: (x) {
          final firstLoad = loaded == null;
          loaded ??= x;
          if (name.text.isEmpty) {
            name.text = x.name;
          }
          if (firstLoad) {
            status = x.status;
          }
          return form(context);
        },
      );
    }
    return form(context);
  }

  Widget form(BuildContext context) => Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AppTextField(
          controller: name,
          label: 'Nama supplier',
          enabled: !saving,
          errorText: error.isEmpty ? null : error,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: phone,
          label: 'Nomor telepon',
          enabled: !saving,
        ),
        const SizedBox(height: 12),
        AppTextField(controller: address, label: 'Alamat', enabled: !saving),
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
