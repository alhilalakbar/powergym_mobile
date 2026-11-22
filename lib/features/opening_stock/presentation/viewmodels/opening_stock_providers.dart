import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/opening_stock/data/models/opening_stock_models.dart';
import 'package:powergym_mobile/features/opening_stock/data/repositories/opening_stock_repository.dart';

final openingStockRepositoryProvider = Provider<OpeningStockRepository>(
  (ref) => OpeningStockRepository(ref.watch(apiClientProvider)),
);

class OpeningStockQuery {
  const OpeningStockQuery({this.page = 1, this.search = '', this.status});
  final int page;
  final String search;
  final String? status;
  @override
  bool operator ==(Object other) =>
      other is OpeningStockQuery &&
      other.page == page &&
      other.search == search &&
      other.status == status;
  @override
  int get hashCode => Object.hash(page, search, status);
}

final openingStockListProvider = FutureProvider.autoDispose
    .family<PageResult<OpeningStockModel>, OpeningStockQuery>(
      (ref, query) => ref
          .watch(openingStockRepositoryProvider)
          .list(page: query.page, search: query.search, status: query.status),
    );

final openingStockDetailProvider = FutureProvider.autoDispose
    .family<OpeningStockModel, int>(
      (ref, id) => ref.watch(openingStockRepositoryProvider).detail(id),
    );
