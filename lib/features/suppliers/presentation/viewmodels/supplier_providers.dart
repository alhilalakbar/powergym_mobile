import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/suppliers/data/models/supplier_model.dart';
import 'package:powergym_mobile/features/suppliers/data/queries/supplier_query.dart';
import 'package:powergym_mobile/features/suppliers/data/repositories/supplier_repository.dart';

final supplierRepositoryProvider = Provider<SupplierRepository>(
  (ref) => SupplierRepository(ref.watch(apiClientProvider)),
);
final supplierListProvider = FutureProvider.autoDispose
    .family<PageResult<SupplierModel>, SupplierQuery>(
      (ref, query) => ref.watch(supplierRepositoryProvider).suppliers(query),
    );
final supplierDetailProvider = FutureProvider.autoDispose
    .family<SupplierModel, int>(
      (ref, id) => ref.watch(supplierRepositoryProvider).supplier(id),
    );
