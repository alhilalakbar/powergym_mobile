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
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/categories/data/models/category_model.dart';
import 'package:powergym_mobile/features/categories/data/queries/category_query.dart';
import 'package:powergym_mobile/features/categories/presentation/viewmodels/category_providers.dart';

class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  final TextEditingController search = TextEditingController();

  Timer? timer;
  int page = 1;
  String value = '';

  bool get authorized => [
    'Owner',
    'Admin',
  ].contains(ref.watch(authControllerProvider).user?.roleName);

  CategoryQuery get query =>
      CategoryQuery(page: page, search: value, status: 'aktif');

  @override
  void dispose() {
    timer?.cancel();
    search.dispose();
    super.dispose();
  }

  void _onSearch(String input) {
    timer?.cancel();

    timer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;

      setState(() {
        value = input.trim();
        page = 1;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(categoryListProvider(query));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(categoryListProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: search,
            decoration: const InputDecoration(
              labelText: 'Cari kategori',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: _onSearch,
          ),
          const SizedBox(height: 16),
          async.when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Kategori tidak dapat dimuat.',
              onRetry: () {
                ref.invalidate(categoryListProvider(query));
              },
            ),
            data: _list,
          ),
        ],
      ),
    );
  }

  Widget _list(PageResult<CategoryModel> result) {
    if (result.items.isEmpty) {
      return EmptyState(
        message: value.isEmpty
            ? 'Belum ada kategori.'
            : 'Kategori tidak ditemukan.',
      );
    }

    return Column(
      children: [
        for (final item in result.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppListCard(
              onTap: () => context.push('/categories/${item.id}'),
              leading: const Icon(
                Icons.category_outlined,
                color: AppColors.primary,
              ),
              title: Text(
                item.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        _pager(result),
      ],
    );
  }

  Widget _pager(PageResult<CategoryModel> result) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: 8,
      children: [
        Text('Halaman ${result.meta.currentPage} dari ${result.meta.lastPage}'),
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
}
