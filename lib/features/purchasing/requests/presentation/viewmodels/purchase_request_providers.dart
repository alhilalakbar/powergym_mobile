import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/models/purchase_request_models.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/repositories/purchase_request_repository.dart';

class PurchaseRequestQuery {
  const PurchaseRequestQuery({
    this.page = 1,
    this.status,
    this.search = '',
    this.lifecycle = 'berjalan',
  });
  final int page;
  final String? status;
  final String search, lifecycle;
  @override
  bool operator ==(Object other) =>
      other is PurchaseRequestQuery &&
      other.page == page &&
      other.status == status &&
      other.search == search &&
      other.lifecycle == lifecycle;
  @override
  int get hashCode => Object.hash(page, status, search, lifecycle);
}

final purchaseRequestRepositoryProvider = Provider<PurchaseRequestRepository>(
  (ref) => PurchaseRequestRepository(ref.watch(apiClientProvider)),
);

final purchaseRequestListProvider = FutureProvider.autoDispose
    .family<PageResult<PurchaseRequestModel>, PurchaseRequestQuery>(
      (ref, query) => ref
          .watch(purchaseRequestRepositoryProvider)
          .list(
            page: query.page,
            status: query.status,
            search: query.search,
            lifecycle: query.lifecycle,
          ),
    );

final purchaseRequestDetailProvider = FutureProvider.autoDispose
    .family<PurchaseRequestModel, int>(
      (ref, id) => ref.watch(purchaseRequestRepositoryProvider).detail(id),
    );
