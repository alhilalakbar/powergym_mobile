import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/recycle_bin/data/models/recycle_bin_models.dart';
import 'package:powergym_mobile/features/recycle_bin/data/repositories/recycle_bin_repository.dart';

class RecycleBinQuery {
  const RecycleBinQuery({this.page = 1, this.search = '', this.type = 'all'});
  final int page;
  final String search, type;
  @override
  bool operator ==(Object other) =>
      other is RecycleBinQuery &&
      other.page == page &&
      other.search == search &&
      other.type == type;
  @override
  int get hashCode => Object.hash(page, search, type);
}

final recycleBinRepositoryProvider = Provider<RecycleBinRepository>(
  (ref) => RecycleBinRepository(ref.watch(apiClientProvider)),
);

final recycleBinListProvider = FutureProvider.autoDispose
    .family<PageResult<RecycleBinItemModel>, RecycleBinQuery>(
      (ref, query) => ref
          .watch(recycleBinRepositoryProvider)
          .items(page: query.page, search: query.search, type: query.type),
    );
