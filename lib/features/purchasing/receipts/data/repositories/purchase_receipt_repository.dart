import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/purchasing/receipts/data/models/purchase_receipt_models.dart';

class PurchaseReceiptRepository {
  const PurchaseReceiptRepository(this._api);
  final ApiClient _api;
  Future<PageResult<PurchaseReceiptModel>> receipts({
    int page = 1,
    String search = '',
  }) async {
    final response = await _api.get<List<Object?>>(
      'penerimaan-pembelian',
      queryParameters: {
        'page': page,
        'per_page': 20,
        if (search.trim().isNotEmpty) 'search': search.trim(),
      },
      decoder: (data) => (data as List).toList(growable: false),
    );
    return PageResult(
      (response.data ?? const [])
          .map(PurchaseReceiptModel.fromJson)
          .toList(growable: false),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<PurchaseReceiptModel> detail(int id) async {
    final response = await _api.get<Map<String, dynamic>>(
      'penerimaan-pembelian/$id',
      decoder: (data) => (data as Map).cast<String, dynamic>(),
    );

    return PurchaseReceiptModel.fromJson(response.data);
  }
}
