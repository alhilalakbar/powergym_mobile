import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:powergym_mobile/widgets/app_list_card.dart';
import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/suppliers/data/models/supplier_model.dart';
import 'package:powergym_mobile/features/suppliers/data/queries/supplier_query.dart';
import 'package:powergym_mobile/features/suppliers/presentation/viewmodels/supplier_providers.dart';

class SuppliersPage extends ConsumerStatefulWidget {
  const SuppliersPage({super.key});

  @override
  ConsumerState<SuppliersPage> createState() => _SuppliersPageState();
}

class _SuppliersPageState extends ConsumerState<SuppliersPage> {
  final search = TextEditingController();
  Timer? timer;
  int page = 1;
  String value = '';

  SupplierQuery get query =>
      SupplierQuery(page: page, search: value, status: 'aktif');

  @override
  void dispose() {
    timer?.cancel();
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(supplierListProvider(query));

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(supplierListProvider),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: search,
            decoration: const InputDecoration(
              labelText: 'Cari nama atau kode supplier',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) {
              timer?.cancel();
              timer = Timer(const Duration(milliseconds: 350), () {
                if (mounted) {
                  setState(() {
                    value = v.trim();
                    page = 1;
                  });
                }
              });
            },
          ),
          const SizedBox(height: 16),
          async.when(
            loading: () => const LoadingState(),
            error: (e, _) => ErrorState(
              message: e is AppException
                  ? e.userMessage
                  : 'Supplier tidak dapat dimuat.',
              onRetry: () => ref.invalidate(supplierListProvider(query)),
            ),
            data: _list,
          ),
        ],
      ),
    );
  }

  Widget _list(PageResult<SupplierModel> result) {
    if (result.items.isEmpty) {
      return EmptyState(
        message: value.isEmpty
            ? 'Belum ada supplier.'
            : 'Supplier tidak ditemukan.',
      );
    }

    return Column(
      children: [
        for (final s in result.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppListCard(
              onTap: () => context.push('/suppliers/${s.id}'),
              leading: const Icon(
                Icons.local_shipping_outlined,
                color: AppColors.primary,
              ),
              title: Text(
                s.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(s.code),
              content: Text(s.phone ?? '-'),
            ),
          ),
        _pager(result),
      ],
    );
  }

  Widget _pager(PageResult<SupplierModel> result) => Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: 8,
        children: [
          Text(
            'Halaman ${result.meta.currentPage} dari ${result.meta.lastPage}',
          ),
          Row(
            children: [
              IconButton(
                onPressed: page > 1 ? () => setState(() => page--) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                onPressed: page < result.meta.lastPage
                    ? () => setState(() => page++)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      );
}
