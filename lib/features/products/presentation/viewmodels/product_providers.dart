import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/products/data/models/product_model.dart';
import 'package:powergym_mobile/features/products/data/queries/product_query.dart';
import 'package:powergym_mobile/features/products/data/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(ref.watch(apiClientProvider)),
);
final productListProvider = FutureProvider.autoDispose
    .family<PageResult<ProductModel>, ProductQuery>(
      (ref, query) => ref.watch(productRepositoryProvider).products(query),
    );
final cashierProductListProvider = FutureProvider.autoDispose
    .family<PageResult<ProductModel>, String>(
      (ref, search) => ref.watch(productRepositoryProvider).cashierProducts(search: search),
    );
final productDetailProvider = FutureProvider.autoDispose
    .family<ProductModel, int>(
      (ref, id) => ref.watch(productRepositoryProvider).product(id),
    );
