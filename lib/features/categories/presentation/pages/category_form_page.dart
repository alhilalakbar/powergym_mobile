import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_fields.dart';
import 'package:powergym_mobile/features/categories/data/models/category_model.dart';
import 'package:powergym_mobile/features/categories/data/payloads/category_payload.dart';
import 'package:powergym_mobile/features/categories/presentation/viewmodels/category_providers.dart';

class CategoryFormPage extends ConsumerStatefulWidget {
  const CategoryFormPage({super.key, this.category, this.categoryId});
  final CategoryModel? category;
  final int? categoryId;
  @override
  ConsumerState<CategoryFormPage> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<CategoryFormPage> {
  late final TextEditingController name;
  CategoryModel? loaded;
  bool saving = false;
  String? error;
  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.category?.name);
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (name.text.trim().isEmpty) {
      setState(() => error = 'Nama kategori wajib diisi.');
      return;
    }
    setState(() => saving = true);
    try {
      final current = widget.category ?? loaded;
      final r = ref.read(categoryRepositoryProvider);
      if (current == null)
        await r.createCategory(CategoryPayload(name: name.text.trim()));
      else
        await r.updateCategory(
          current.id,
          CategoryPayload(name: name.text.trim()),
        );
      if (mounted) context.pop(true);
    } catch (e) {
      if (mounted)
        setState(() {
          saving = false;
          error = e is AppException
              ? e.userMessage
              : 'Gagal menyimpan kategori.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.category == null && widget.categoryId != null) {
      final a = ref.watch(categoryDetailProvider(widget.categoryId!));
      return a.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text(e.toString()))),
        data: (x) {
          loaded ??= x;
          if (name.text.isEmpty) {
            name.text = x.name;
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
          label: 'Nama kategori',
          enabled: !saving,
          errorText: error,
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: saving ? null : save,
          child: Text(saving ? 'Menyimpan...' : 'Simpan'),
        ),
      ],
    ),
  );
}
