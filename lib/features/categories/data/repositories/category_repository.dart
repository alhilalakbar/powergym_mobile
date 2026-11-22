import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/categories/data/models/category_model.dart';
import 'package:powergym_mobile/features/categories/data/payloads/category_payload.dart';
import 'package:powergym_mobile/features/categories/data/queries/category_query.dart';

class CategoryRepository {
  const CategoryRepository(this._api);
  final ApiClient _api;

  Future<PageResult<CategoryModel>> categories(CategoryQuery query) =>
      _list('kategori-produk', query.parameters, CategoryModel.fromJson);

  Future<CategoryModel> category(int id) =>
      _get('kategori-produk/$id', CategoryModel.fromJson);

  Future<CategoryModel> createCategory(CategoryPayload payload) =>
      _save('kategori-produk', payload.toJson(), CategoryModel.fromJson);

  Future<CategoryModel> updateCategory(int id, CategoryPayload payload) =>
      _save(
        'kategori-produk/$id',
        payload.toJson(),
        CategoryModel.fromJson,
        put: true,
      );

  Future<void> deactivateCategory(int id) =>
      _action('kategori-produk/$id/deactivate');

  Future<PageResult<T>> _list<T>(
    String path,
    Map<String, dynamic> query,
    T Function(Object?) decode,
  ) async {
    final response = await _api.get<List<Object?>>(
      path,
      queryParameters: query,
      decoder: (data) => (data as List).toList(growable: false),
    );
    return PageResult(
      (response.data ?? const []).map(decode).toList(growable: false),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<T> _get<T>(String path, T Function(Object?) decode) async {
    final response = await _api.get<T>(path, decoder: decode);
    if (response.data == null) {
      throw StateError('Category response tidak memiliki data.');
    }
    return response.data!;
  }

  Future<T> _save<T>(
    String path,
    Map<String, dynamic> data,
    T Function(Object?) decode, {
    bool put = false,
  }) async {
    final response = put
        ? await _api.put<T>(path, data: data, decoder: decode)
        : await _api.post<T>(path, data: data, decoder: decode);
    if (response.data == null) {
      throw StateError('Category response tidak memiliki data.');
    }
    return response.data!;
  }

  Future<void> _action(String path) async => _api.post<Object?>(path);
}
