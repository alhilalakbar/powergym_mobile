import 'dart:typed_data';

import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/sales/data/models/sales_models.dart';

class SalesRepository {
  const SalesRepository(this._api);
  final ApiClient _api;

  Future<PageResult<SaleModel>> sales({
    int page = 1,
    String? status,
    String? method,
    String? search,
  }) async {
    final response = await _api.get<List<Object?>>(
      'sales',
      queryParameters: {
        'page': page,
        'per_page': 20,
        ...?status == null ? null : {'status_pembayaran': status},
        ...?method == null ? null : {'metode_pembayaran': method},
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
      },
      decoder: (data) => (data as List).toList(growable: false),
    );
    return PageResult(
      (response.data ?? const []).map(SaleModel.fromJson).toList(),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<SaleModel> sale(int id) async {
    final response = await _api.get<Object?>('sales/$id');
    return SaleModel.fromJson(response.data);
  }

  Future<SaleModel> create({
    required String method,
    required List<Map<String, int>> details,
  }) async {
    final response = await _api.post<Object?>(
      'sales',
      data: {'metode_pembayaran': method, 'details': details},
    );
    return SaleModel.fromJson(response.data);
  }

  Future<SaleModel> uploadProof(int id, String filePath) async {
    final response = await _api.postMultipart<Object?>(
      'sales/$id/proof',
      field: 'bukti_pembayaran',
      filePath: filePath,
    );
    return SaleModel.fromJson(response.data);
  }

  Future<SaleModel> confirm(int id) async => _action('sales/$id/confirm');
  Future<SaleModel> cancel(int id) async => _action('sales/$id/cancel');
  Future<SaleModel> _action(String path) async {
    final response = await _api.post<Object?>(path);
    return SaleModel.fromJson(response.data);
  }

  Future<Uint8List> proof(int id) =>
      _api.getBinary('reports/payment-proofs/sales/$id');
}
