import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/suppliers/data/models/supplier_model.dart';
import 'package:powergym_mobile/features/suppliers/data/queries/supplier_query.dart';
import 'package:powergym_mobile/features/suppliers/presentation/viewmodels/supplier_providers.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/models/purchase_request_models.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/repositories/purchase_request_repository.dart';
import 'package:powergym_mobile/features/purchasing/stock_purchases/data/models/stock_purchase_models.dart';
import 'package:powergym_mobile/features/purchasing/stock_purchases/data/repositories/stock_purchase_repository.dart';

final stockPurchaseRepositoryProvider = Provider<StockPurchaseRepository>(
  (ref) => StockPurchaseRepository(ref.watch(apiClientProvider)),
);
final approvedPurchaseRequestsProvider = FutureProvider.autoDispose
    .family<PageResult<PurchaseRequestModel>, int>(
      (ref, page) =>
          PurchaseRequestRepository(ref.watch(apiClientProvider))
              .list(page: page, lifecycle: 'semua', status: 'disetujui'),
    );
final activeSuppliersProvider = FutureProvider.autoDispose
    .family<PageResult<SupplierModel>, SupplierQuery>(
      (ref, query) => ref.watch(supplierRepositoryProvider).suppliers(query),
    );

class StockPurchaseQuery {
  const StockPurchaseQuery({
    this.page = 1,
    this.lifecycle = 'berjalan',
    this.search = '',
    this.purchaseStatus,
    this.paymentStatus,
    this.receiptStatus,
  });
  final int page;
  final String lifecycle, search;
  final String? purchaseStatus, paymentStatus, receiptStatus;
  @override
  bool operator ==(Object other) =>
      other is StockPurchaseQuery &&
      other.page == page &&
      other.lifecycle == lifecycle &&
      other.search == search &&
      other.purchaseStatus == purchaseStatus &&
      other.paymentStatus == paymentStatus &&
      other.receiptStatus == receiptStatus;
  @override
  int get hashCode => Object.hash(
    page,
    lifecycle,
    search,
    purchaseStatus,
    paymentStatus,
    receiptStatus,
  );
}

final stockPurchaseListProvider = FutureProvider.autoDispose
    .family<PageResult<StockPurchaseModel>, StockPurchaseQuery>(
      (ref, query) => ref
          .watch(stockPurchaseRepositoryProvider)
          .list(
            page: query.page,
            lifecycle: query.lifecycle,
            search: query.search,
            purchaseStatus: query.purchaseStatus,
            paymentStatus: query.paymentStatus,
            receiptStatus: query.receiptStatus,
          ),
    );
final stockPurchaseDetailProvider = FutureProvider.autoDispose
    .family<StockPurchaseModel, int>(
      (ref, id) => ref.watch(stockPurchaseRepositoryProvider).detail(id),
    );

class StockPurchaseMutationState {
  const StockPurchaseMutationState({this.busy = false, this.error});
  final bool busy;
  final Object? error;
}

final stockPurchaseMutationProvider =
    NotifierProvider.autoDispose<
      StockPurchaseMutationController,
      StockPurchaseMutationState
    >(StockPurchaseMutationController.new);

class StockPurchaseMutationController
    extends Notifier<StockPurchaseMutationState> {
  @override
  StockPurchaseMutationState build() => const StockPurchaseMutationState();

  Future<StockPurchaseModel> updatePurchase(
    int id, {
    required int supplierId,
    required String paymentMethod,
    required List<StockPurchaseDetailInput> details,
  }) async {
    if (state.busy) {
      throw StateError('Operasi pembelian sedang diproses.');
    }
    final keepAlive = ref.keepAlive();
    state = const StockPurchaseMutationState(busy: true);
    try {
      final result = await ref
          .read(stockPurchaseRepositoryProvider)
          .update(
            id,
            supplierId: supplierId,
            paymentMethod: paymentMethod,
            details: details,
          );
      if (ref.mounted) {
        state = const StockPurchaseMutationState();
        ref.invalidate(stockPurchaseDetailProvider(id));
        ref.invalidate(stockPurchaseListProvider);
      }
      return result;
    } catch (error) {
      if (ref.mounted) state = StockPurchaseMutationState(error: error);
      rethrow;
    } finally {
      keepAlive.close();
    }
  }
}
