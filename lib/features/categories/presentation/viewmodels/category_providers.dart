import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/categories/data/models/category_model.dart';
import 'package:powergym_mobile/features/categories/data/queries/category_query.dart';
import 'package:powergym_mobile/features/categories/data/repositories/category_repository.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(apiClientProvider)),
);

final categoryListProvider = FutureProvider.autoDispose
    .family<PageResult<CategoryModel>, CategoryQuery>(
      (ref, query) => ref.watch(categoryRepositoryProvider).categories(query),
    );

final productCategoryListProvider = FutureProvider.autoDispose
    .family<PageResult<CategoryModel>, CategoryQuery>(
      (ref, query) => ref.watch(categoryRepositoryProvider).categories(query),
    );

final categoryDetailProvider = FutureProvider.autoDispose
    .family<CategoryModel, int>(
      (ref, id) => ref.watch(categoryRepositoryProvider).category(id),
    );

final activeCategoryProvider = FutureProvider.autoDispose(
  (ref) => ref
      .watch(categoryRepositoryProvider)
      .categories(const CategoryQuery(status: 'aktif')),
);
