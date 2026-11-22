import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/products/presentation/viewmodels/product_providers.dart';
import 'package:powergym_mobile/features/sales/data/models/sales_models.dart';
import 'package:powergym_mobile/features/sales/data/repositories/sales_repository.dart';

final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => SalesRepository(ref.watch(apiClientProvider)),
);

class SalesListQuery {
  const SalesListQuery({this.page = 1, this.status, this.method, this.search});
  final int page;
  final String? status, method, search;
  @override
  bool operator ==(Object other) =>
      other is SalesListQuery &&
      other.page == page &&
      other.status == status &&
      other.method == method &&
      other.search == search;
  @override
  int get hashCode => Object.hash(page, status, method, search);
}

final salesListProvider = FutureProvider.autoDispose
    .family<PageResult<SaleModel>, SalesListQuery>(
      (ref, q) => ref
          .watch(salesRepositoryProvider)
          .sales(
            page: q.page,
            status: q.status,
            method: q.method,
            search: q.search,
          ),
    );
final saleDetailProvider = FutureProvider.autoDispose.family<SaleModel, int>(
  (ref, id) => ref.watch(salesRepositoryProvider).sale(id),
);

class SalesMutationState {
  const SalesMutationState({this.busy = false, this.error});
  final bool busy;
  final Object? error;
}

final salesMutationProvider =
    NotifierProvider.autoDispose<SalesMutationController, SalesMutationState>(
      SalesMutationController.new,
    );

class SalesMutationController extends Notifier<SalesMutationState> {
  @override
  SalesMutationState build() => const SalesMutationState();
  Future<T> _run<T>(Future<T> Function() action) async {
    if (state.busy) throw StateError('Operasi penjualan sedang diproses.');
    state = const SalesMutationState(busy: true);
    try {
      final result = await action();
      if (ref.mounted) state = const SalesMutationState();
      return result;
    } catch (error) {
      if (ref.mounted) state = SalesMutationState(error: error);
      rethrow;
    }
  }

  Future<SaleModel> create({
    required String method,
    required List<Map<String, int>> details,
  }) async {
    final result = await _run(
      () => ref
          .read(salesRepositoryProvider)
          .create(method: method, details: details),
    );
    _invalidate(result);
    return result;
  }

  Future<SaleModel> uploadProof(int id, String path) =>
      _run(() => ref.read(salesRepositoryProvider).uploadProof(id, path))
          .then((result) {
            _invalidate(result);
            return result;
          });
  Future<SaleModel> confirm(int id) =>
      _run(() => ref.read(salesRepositoryProvider).confirm(id)).then((result) {
        _invalidate(result);
        return result;
      });
  Future<SaleModel> cancel(int id) =>
      _run(() => ref.read(salesRepositoryProvider).cancel(id)).then((result) {
        _invalidate(result);
        return result;
      });

  void _invalidate(SaleModel result) {
    if (!ref.mounted) return;
    ref.invalidate(salesListProvider);
    ref.invalidate(saleDetailProvider(result.id));
    ref.invalidate(cashierProductListProvider);
    ref.invalidate(productListProvider);
    ref.invalidate(productDetailProvider);
  }
}
