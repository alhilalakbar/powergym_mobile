import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/products/data/models/product_model.dart';
import 'package:powergym_mobile/features/products/data/payloads/product_payload.dart';
import 'package:powergym_mobile/features/products/data/queries/product_query.dart';

class ProductRepository {
  const ProductRepository(this._api);
  final ApiClient _api;

  Future<PageResult<ProductModel>> products(ProductQuery query) =>
      _list('produk', query.parameters, ProductModel.fromJson);
  Future<PageResult<ProductModel>> cashierProducts({int page = 1, String search = ''}) =>
      _list('cashier/products', {
        'page': page,
        'per_page': 20,
        if (search.trim().isNotEmpty) 'search': search.trim(),
      }, ProductModel.fromJson);
  Future<ProductModel> product(int id) => _get('produk/$id', ProductModel.fromJson);
  Future<ProductModel> createProduct(ProductPayload payload) =>
      _save('produk', payload.toJson(), ProductModel.fromJson);
  Future<ProductModel> updateProduct(int id, ProductPayload payload) =>
      _save('produk/$id', payload.toJson(), ProductModel.fromJson, put: true);
  Future<void> deactivateProduct(int id) => _action('produk/$id/deactivate');

  Future<PageResult<T>> _list<T>(String path, Map<String, dynamic> query, T Function(Object?) decode) async {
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
    if (response.data == null) throw StateError('Product response tidak memiliki data.');
    return response.data!;
  }
  Future<T> _save<T>(String path, Map<String, dynamic> data, T Function(Object?) decode, {bool put = false}) async {
    final response = put ? await _api.put<T>(path, data: data, decoder: decode) : await _api.post<T>(path, data: data, decoder: decode);
    if (response.data == null) throw StateError('Product response tidak memiliki data.');
    return response.data!;
  }
  Future<void> _action(String path) async => _api.post<Object?>(path);
}
