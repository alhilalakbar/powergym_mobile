import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/opening_stock/data/models/opening_stock_models.dart';

class OpeningStockRepository {
  const OpeningStockRepository(this._api);
  final ApiClient _api;

  Future<PageResult<OpeningStockModel>> list({
    int page = 1,
    String search = '',
    String? status,
  }) async {
    final response = await _api.get<List<Object?>>(
      'stok-awal',
      queryParameters: {
        'page': page,
        'per_page': 20,
        if (search.trim().isNotEmpty) 'search': search.trim(),
        ...?status == null ? null : {'status_stok_awal': status},
      },
      decoder: (data) => (data as List).toList(growable: false),
    );
    return PageResult(
      (response.data ?? const []).map(OpeningStockModel.fromJson).toList(),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<OpeningStockModel> detail(int id) async {
    final response = await _api.get<Object?>('stok-awal/$id');
    return OpeningStockModel.fromJson(response.data);
  }

  Future<OpeningStockModel> create({
    String? note,
    required List<Map<String, dynamic>> details,
  }) => _save('stok-awal', note, details);

  Future<OpeningStockModel> update(
    int id, {
    String? note,
    required List<Map<String, dynamic>> details,
  }) => _save('stok-awal/$id', note, details, put: true);

  Future<OpeningStockModel> _save(
    String path,
    String? note,
    List<Map<String, dynamic>> details, {
    bool put = false,
  }) async {
    final data = {'catatan': note, 'details': details};
    final response = put
        ? await _api.put<Object?>(path, data: data)
        : await _api.post<Object?>(path, data: data);
    return OpeningStockModel.fromJson(response.data);
  }

  Future<OpeningStockModel> post(int id) async {
    final response = await _api.post<Object?>('stok-awal/$id/post');
    return OpeningStockModel.fromJson(response.data);
  }

  Future<void> delete(int id) async {
    await _api.delete<Object?>('stok-awal/$id');
  }
}
