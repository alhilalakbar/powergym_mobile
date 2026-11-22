import 'dart:typed_data';

import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/models/purchase_request_models.dart';

class PurchaseRequestRepository {
  const PurchaseRequestRepository(this._api);
  final ApiClient _api;

  Future<PageResult<PurchaseRequestModel>> list({
    int page = 1,
    String? status,
    String search = '',
    String lifecycle = 'berjalan',
  }) async {
    final response = await _api.get<List<Object?>>(
      'permintaan-pembelian',
      queryParameters: {
        'page': page,
        'per_page': 20,
        'lifecycle': lifecycle,
        ...?status == null ? null : {'status_permintaan': status},
        if (search.trim().isNotEmpty) 'search': search.trim(),
      },
      decoder: (data) => (data as List).toList(growable: false),
    );
    return PageResult(
      (response.data ?? const [])
          .map(PurchaseRequestModel.fromJson)
          .toList(growable: false),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<PurchaseRequestModel> detail(int id) async {
    final response = await _api.get<Object?>('permintaan-pembelian/$id');
    return PurchaseRequestModel.fromJson(response.data);
  }

  Future<PurchaseRequestModel> create({
    String? reason,
    String? note,
    required List<Map<String, dynamic>> details,
  }) => _save('permintaan-pembelian', {
    'alasan': reason,
    'catatan': note,
    'details': details,
  });

  Future<PurchaseRequestModel> update(
    int id, {
    String? reason,
    String? note,
    required List<Map<String, dynamic>> details,
  }) => _save('permintaan-pembelian/$id', {
    'alasan': reason,
    'catatan': note,
    'details': details,
  }, put: true);

  Future<PurchaseRequestModel> decide(
    int id, {
    required String status,
    String? note,
    required List<Map<String, dynamic>> details,
  }) => _save('permintaan-pembelian/$id/keputusan', {
    'status': status,
    'catatan': note,
    'details': details,
  });

  Future<Uint8List> document(int id, String type) async {
    if (type != 'request' && type != 'approval') {
      throw ArgumentError.value(type, 'type');
    }
    final bytes = await _api.getBinary(
      'permintaan-pembelian/$id/documents/$type',
    );
    if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
      throw const FormatException('Dokumen purchasing bukan PDF yang valid.');
    }
    return bytes;
  }

  Future<PurchaseRequestModel> _save(
    String path,
    Map<String, dynamic> data, {
    bool put = false,
  }) async {
    final response = put
        ? await _api.put<Object?>(path, data: data)
        : await _api.post<Object?>(path, data: data);
    return PurchaseRequestModel.fromJson(response.data);
  }
}
