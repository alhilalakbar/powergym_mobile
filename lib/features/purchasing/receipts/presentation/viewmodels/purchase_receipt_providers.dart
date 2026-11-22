import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/purchasing/receipts/data/models/purchase_receipt_models.dart';
import 'package:powergym_mobile/features/purchasing/receipts/data/repositories/purchase_receipt_repository.dart';

class PurchaseReceiptQuery {
  const PurchaseReceiptQuery({this.page = 1, this.search = ''});
  final int page;
  final String search;
  @override
  bool operator ==(Object other) =>
      other is PurchaseReceiptQuery &&
      other.page == page &&
      other.search == search;
  @override
  int get hashCode => Object.hash(page, search);
}

final purchaseReceiptRepositoryProvider = Provider<PurchaseReceiptRepository>(
  (ref) => PurchaseReceiptRepository(ref.watch(apiClientProvider)),
);
final purchaseReceiptListProvider = FutureProvider.autoDispose
    .family<PageResult<PurchaseReceiptModel>, PurchaseReceiptQuery>(
      (ref, query) => ref
          .watch(purchaseReceiptRepositoryProvider)
          .receipts(page: query.page, search: query.search),
    );
final purchaseReceiptDetailProvider = FutureProvider.autoDispose
    .family<PurchaseReceiptModel, int>(
      (ref, id) => ref.watch(purchaseReceiptRepositoryProvider).detail(id),
    );
