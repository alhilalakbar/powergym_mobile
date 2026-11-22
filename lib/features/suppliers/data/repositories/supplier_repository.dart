import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/suppliers/data/models/supplier_model.dart';
import 'package:powergym_mobile/features/suppliers/data/payloads/supplier_payload.dart';
import 'package:powergym_mobile/features/suppliers/data/queries/supplier_query.dart';

class SupplierRepository {
  const SupplierRepository(this._api);
  final ApiClient _api;

  Future<PageResult<SupplierModel>> suppliers(SupplierQuery query) =>
      _list('supplier', query.parameters, SupplierModel.fromJson);
  Future<SupplierModel> supplier(int id) =>
      _get('supplier/$id', SupplierModel.fromJson);
  Future<SupplierModel> createSupplier(SupplierPayload payload) =>
      _save('supplier', payload.toJson(), SupplierModel.fromJson);
  Future<SupplierModel> updateSupplier(int id, SupplierPayload payload) =>
      _save('supplier/$id', payload.toJson(), SupplierModel.fromJson, put: true);
  Future<void> deactivateSupplier(int id) => _action('supplier/$id/deactivate');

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
    if (response.data == null) throw StateError('Supplier response tidak memiliki data.');
    return response.data!;
  }
  Future<T> _save<T>(String path, Map<String, dynamic> data, T Function(Object?) decode, {bool put = false}) async {
    final response = put ? await _api.put<T>(path, data: data, decoder: decode) : await _api.post<T>(path, data: data, decoder: decode);
    if (response.data == null) throw StateError('Supplier response tidak memiliki data.');
    return response.data!;
  }
  Future<void> _action(String path) async => _api.post<Object?>(path);
}
