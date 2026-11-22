import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/recycle_bin/data/models/recycle_bin_models.dart';

class RecycleBinRepository {
  const RecycleBinRepository(this._api);
  final ApiClient _api;

  Future<PageResult<RecycleBinItemModel>> items({
    int page = 1,
    String search = '',
    String? type,
  }) async {
    final response = await _api.get<List<Object?>>(
      'recycle-bin',
      queryParameters: {
        'page': page,
        'per_page': 20,
        if (search.trim().isNotEmpty) 'search': search.trim(),
        if (type != null && type != 'all') 'type': type,
      },
      decoder: (data) => (data as List).toList(growable: false),
    );
    return PageResult(
      (response.data ?? const [])
          .map(RecycleBinItemModel.fromJson)
          .toList(growable: false),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<void> restore(String type, int id) async {
    await _api.post<Object?>('recycle-bin/$type/$id/restore');
  }
}
