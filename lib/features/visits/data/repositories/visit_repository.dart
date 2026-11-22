import 'dart:typed_data';

import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/visits/data/models/visit_models.dart';

class VisitRepository {
  const VisitRepository(this._api);
  final ApiClient _api;
  Future<VisitListResult> visits({
    int page = 1,
    String? status,
    String? method,
    String? search,
    String? dateFrom,
    String? dateTo,
  }) async {
    final response = await _api.get<List<Object?>>(
      'visits',
      queryParameters: {
        'page': page,
        'per_page': 20,
        if (status != null) 'status_pembayaran': status,
        if (method != null) 'metode_pembayaran': method,
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
        if (dateFrom != null) 'date_from': dateFrom,
        if (dateTo != null) 'date_to': dateTo,
      },
      decoder: (data) => (data as List).toList(growable: false),
    );
    return VisitListResult(
      (response.data ?? const []).map(VisitModel.fromJson).toList(),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<VisitModel> visit(int id) async =>
      VisitModel.fromJson((await _api.get<Object?>('visits/$id')).data);
  Future<VisitModel> create(String method) async => VisitModel.fromJson(
    (await _api.post<Object?>(
      'visits',
      data: {'metode_pembayaran': method},
    )).data,
  );
  Future<VisitModel> uploadProof(int id, String path) async =>
      VisitModel.fromJson(
        (await _api.postMultipart<Object?>(
          'visits/$id/proof',
          field: 'bukti_pembayaran',
          filePath: path,
        )).data,
      );
  Future<VisitModel> confirm(int id) async => VisitModel.fromJson(
    (await _api.post<Object?>('visits/$id/confirm')).data,
  );
  Future<VisitModel> cancel(int id) async =>
      VisitModel.fromJson((await _api.post<Object?>('visits/$id/cancel')).data);
  Future<Uint8List> proof(int id) =>
      _api.getBinary('reports/payment-proofs/visits/$id');
}
