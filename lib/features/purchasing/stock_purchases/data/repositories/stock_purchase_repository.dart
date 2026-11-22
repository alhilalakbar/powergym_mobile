import 'dart:typed_data';

import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/purchasing/stock_purchases/data/models/stock_purchase_models.dart';

class StockPurchaseRepository {
  const StockPurchaseRepository(this._api);
  final ApiClient _api;

  Future<PageResult<StockPurchaseModel>> list({
    int page = 1,
    String lifecycle = 'berjalan',
    String search = '',
    String? purchaseStatus,
    String? paymentStatus,
    String? receiptStatus,
  }) async {
    final response = await _api.get<List<Object?>>(
      'pembelian-stok',
      queryParameters: {
        'page': page,
        'per_page': 20,
        'lifecycle': lifecycle,
        if (search.trim().isNotEmpty) 'search': search.trim(),
        ...?purchaseStatus == null
            ? null
            : {'status_pembelian': purchaseStatus},
        ...?paymentStatus == null ? null : {'status_pembayaran': paymentStatus},
        ...?receiptStatus == null ? null : {'status_penerimaan': receiptStatus},
      },
      decoder: (data) => (data as List).toList(growable: false),
    );
    return PageResult(
      (response.data ?? const [])
          .map(StockPurchaseModel.fromJson)
          .toList(growable: false),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<StockPurchaseModel> detail(int id) async {
    final response = await _api.get<Object?>('pembelian-stok/$id');
    return StockPurchaseModel.fromJson(response.data);
  }

  Future<StockPurchaseModel> create({
    required int requestId,
    required int supplierId,
    required String paymentMethod,
    required List<StockPurchaseDetailInput> details,
    required String idempotencyKey,
  }) => _save(
    'pembelian-stok',
    {
      'id_permintaan': requestId,
      'id_supplier_produk': supplierId,
      'metode_pembayaran': paymentMethod,
      'details': details.map((item) => item.toJson()).toList(),
    },
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<StockPurchaseModel> update(
    int id, {
    required int supplierId,
    required String paymentMethod,
    required List<StockPurchaseDetailInput> details,
  }) => _put('pembelian-stok/$id', {
    'id_supplier_produk': supplierId,
    'metode_pembayaran': paymentMethod,
    'details': details.map((item) => item.toJson()).toList(),
  });

  Future<StockPurchaseModel> confirm(int id) =>
      _save('pembelian-stok/$id/confirm', const {});

  Future<StockPurchaseModel> cancel(int id, {required String reason}) =>
      _save('pembelian-stok/$id/cancel', {'alasan_pembatalan': reason});

  Future<StockPurchaseModel> pay(int id, {String? filePath}) async {
    final response = filePath == null
        ? await _api.post<Object?>('pembelian-stok/$id/pay')
        : await _api.postMultipart<Object?>(
            'pembelian-stok/$id/pay',
            field: 'bukti_pembayaran',
            filePath: filePath,
          );
    return StockPurchaseModel.fromJson(response.data);
  }

  Future<PurchaseReceiptModel> receive(
    int id, {
    String? note,
    required List<Map<String, int>> details,
  }) async {
    final response = await _api.post<Object?>(
      'pembelian-stok/$id/penerimaan',
      data: {
        if (note != null && note.trim().isNotEmpty) 'catatan': note.trim(),
        'details': details,
      },
    );
    return PurchaseReceiptModel.fromJson(response.data);
  }

  Future<Uint8List> downloadDocument(int id, String type) =>
      _api.getBinary('pembelian-stok/$id/documents/$type');

  Future<StockPurchaseModel> uploadDocument(
    int id, {
    required String type,
    required String filePath,
  }) async {
    final response = await _api.postMultipart<Object?>(
      'pembelian-stok/$id/documents/$type',
      field: 'document',
      filePath: filePath,
    );
    return StockPurchaseModel.fromJson(response.data);
  }

  Future<StockPurchaseModel> _save(
    String path,
    Map<String, dynamic> data, {
    Map<String, dynamic>? headers,
  }) async {
    final response = await _api.post<Object?>(
      path,
      data: data,
      headers: headers,
    );
    return StockPurchaseModel.fromJson(response.data);
  }

  Future<StockPurchaseModel> _put(
    String path,
    Map<String, dynamic> data,
  ) async {
    final response = await _api.put<Object?>(path, data: data);
    return StockPurchaseModel.fromJson(response.data);
  }
}
