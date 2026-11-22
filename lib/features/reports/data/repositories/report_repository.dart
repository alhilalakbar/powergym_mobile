import 'dart:typed_data';

import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/reports/data/models/report_models.dart';

class ReportRepository {
  const ReportRepository(this.api);
  final ApiClient api;

  Map<String, dynamic> _period(String? start, String? end) => {
    if (start != null) 'start': start,
    if (end != null) 'end': end,
  };

  Future<ReportSummary> summary({String? start, String? end}) async {
    final r = await api.get<Object?>(
      'reports/summary',
      queryParameters: _period(start, end),
    );
    return ReportSummary.fromJson(r.data);
  }

  Future<List<ReportTrend>> trends({
    required String period,
    required String start,
    required String end,
  }) async {
    final r = await api.get<List<Object?>>(
      'reports/trends',
      queryParameters: {'period': period, 'start': start, 'end': end},
      decoder: (data) => (data as List).toList(),
    );
    return (r.data ?? const []).map(ReportTrend.fromJson).toList();
  }

  Future<ReportComparison> comparison({
    required String period,
    required String start,
    required String end,
  }) async {
    final r = await api.get<Object?>(
      'reports/comparison',
      queryParameters: {'period': period, 'start': start, 'end': end},
    );
    return ReportComparison.fromJson(r.data);
  }

  Future<PageResult<ReportTransaction>> transactions({
    required String category,
    String status = 'semua',
    String? search,
    String? start,
    String? end,
    int page = 1,
  }) async {
    final r = await api.get<List<Object?>>(
      'reports/transactions',
      queryParameters: {
        'category': category,
        'status': status,
        'page': page,
        'per_page': 20,
        ..._period(start, end),
        if (search != null && search.trim().isNotEmpty) 'search': search,
      },
      decoder: (data) => (data as List).toList(),
    );
    return PageResult(
      (r.data ?? const []).map(ReportTransaction.fromJson).toList(),
      PaginationMeta.fromJson(r.meta),
    );
  }

  Future<PageResult<ReportTransaction>> visitTransactions({
    String status = 'semua',
    String? search,
    String? start,
    String? end,
    int page = 1,
  }) => transactions(
    category: 'visit',
    status: status,
    search: search,
    start: start,
    end: end,
    page: page,
  );

  Future<PageResult<Map<String, dynamic>>> products({
    String? start,
    String? end,
    int page = 1,
  }) async {
    final r = await api.get<List<Object?>>(
      'reports/products',
      queryParameters: {..._period(start, end), 'page': page, 'per_page': 20},
      decoder: (data) => (data as List).toList(),
    );
    return PageResult(
      (r.data ?? const []).map((item) => reportMap(item)).toList(),
      PaginationMeta.fromJson(r.meta),
    );
  }

  Future<Map<String, List<Map<String, dynamic>>>> paymentMethods({
    String? start,
    String? end,
  }) async {
    final r = await api.get<Object?>(
      'reports/payment-methods',
      queryParameters: _period(start, end),
    );
    final map = reportMap(r.data);
    return {
      for (final entry in map.entries)
        entry.key: ((entry.value as List?) ?? const [])
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList(),
    };
  }

  Future<ReportModuleData> membership({
    String? start,
    String? end,
    int page = 1,
    String? status,
    String? search,
  }) async {
    final r = await api.get<Object?>(
      'reports/membership',
      queryParameters: {
        ..._period(start, end),
        'page': page,
        'per_page': 20,
        if (status != null) 'status': status,
        if (search != null && search.trim().isNotEmpty) 'search': search,
      },
    );
    return ReportModuleData.fromJson(r.data, r.meta, rowKey: 'transactions');
  }

  Future<ReportModuleData> checkins({
    required String start,
    required String end,
    int page = 1,
    int? memberId,
    int? operatorId,
    int? rfidId,
  }) async {
    final r = await api.get<Object?>(
      'reports/checkins',
      queryParameters: {
        'start': start,
        'end': end,
        'page': page,
        'per_page': 20,
        if (memberId != null) 'id_member': memberId,
        if (operatorId != null) 'id_pengguna': operatorId,
        if (rfidId != null) 'id_rfid_cards': rfidId,
      },
    );
    return ReportModuleData.fromJson(r.data, r.meta);
  }

  Future<ReportModuleData> inventory({
    int page = 1,
    String? search,
    int? categoryId,
  }) async {
    final r = await api.get<Object?>(
      'reports/inventory',
      queryParameters: {
        'page': page,
        'per_page': 20,
        if (search != null && search.trim().isNotEmpty) 'search': search,
        if (categoryId != null) 'id_kategori_produk': categoryId,
      },
    );
    return ReportModuleData.fromJson(r.data, r.meta);
  }

  Future<PageResult<PurchasingReport>> purchases({
    int page = 1,
    String? dateFrom,
    String? dateTo,
    String? search,
    String? receiptStatus,
    String? paymentStatus,
    String? purchaseStatus,
    int? supplierId,
  }) async {
    final r = await api.get<List<Object?>>(
      'reports/purchases',
      queryParameters: {
        'page': page,
        'per_page': 20,
        if (dateFrom != null) 'date_from': dateFrom,
        if (dateTo != null) 'date_to': dateTo,
        if (search != null && search.trim().isNotEmpty) 'search': search,
        if (receiptStatus != null) 'status_penerimaan': receiptStatus,
        if (paymentStatus != null) 'status_pembayaran': paymentStatus,
        if (purchaseStatus != null) 'status_pembelian': purchaseStatus,
        if (supplierId != null) 'id_supplier_produk': supplierId,
      },
      decoder: (data) => (data as List).toList(),
    );
    return PageResult(
      (r.data ?? const []).map(PurchasingReport.fromJson).toList(),
      PaginationMeta.fromJson(r.meta),
    );
  }

  Future<PurchasingReport> purchase(int id) async {
    final r = await api.get<Object?>('reports/purchases/$id');
    return PurchasingReport.fromJson(r.data);
  }

  Future<Uint8List> export(
    String path,
    Map<String, dynamic> query,
  ) => api.getBinary(
    '$path?${Uri(queryParameters: query.map((k, v) => MapEntry(k, '$v'))).query}',
  );

  Future<Uint8List> transactionExport({
    required String format,
    required String category,
    String module = 'legacy',
    String? start,
    String? end,
    String? status,
    String? search,
    List<String> sections = const [
      'summary',
      'trend',
      'comparison',
      'products',
      'payment_methods',
      'transactions',
    ],
  }) => export('reports/sales/export/$format', {
    'module': module,
    'category': category,
    if (start != null) 'start': start,
    if (end != null) 'end': end,
    if (status != null && status != 'semua') 'status': status,
    if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    for (final section in sections) 'sections[]': section,
  });

  Future<Uint8List> checkinExport({
    required String format,
    String? start,
    String? end,
    int? memberId,
    int? operatorId,
    int? rfidId,
  }) => export('reports/checkins/export/$format', {
    if (start != null) 'start': start,
    if (end != null) 'end': end,
    if (memberId != null) 'id_member': memberId,
    if (operatorId != null) 'id_pengguna': operatorId,
    if (rfidId != null) 'id_rfid_cards': rfidId,
  });
  Future<Uint8List> moduleExport({
    required String module,
    required String format,
    String? start,
    String? end,
    String? search,
    int? categoryId,
    int? memberId,
    int? operatorId,
    int? rfidId,
    String? receiptStatus,
    String? paymentStatus,
    String? purchaseStatus,
    int? supplierId,
  }) => export(
    module == 'revenue' || module == 'sales'
        ? 'reports/sales/export/$format'
        : 'reports/$module/export/$format',
    {
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (module == 'sales') 'category': 'sales',
      if (module == 'revenue') 'category': 'all',
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (categoryId != null) 'id_kategori_produk': '$categoryId',
      if (memberId != null) 'id_member': '$memberId',
      if (operatorId != null) 'id_pengguna': '$operatorId',
      if (rfidId != null) 'id_rfid_cards': '$rfidId',
      if (receiptStatus != null) 'status_penerimaan': receiptStatus,
      if (paymentStatus != null) 'status_pembayaran': paymentStatus,
      if (purchaseStatus != null) 'status_pembelian': purchaseStatus,
      if (supplierId != null) 'id_supplier_produk': '$supplierId',
    },
  );
  Future<Uint8List> purchaseExport({
    required String format,
    Map<String, dynamic> query = const {},
  }) => export('reports/purchases/export/$format', query);

  Future<PageResult<ExportHistoryItem>> exportHistory({int page = 1}) async {
    final response = await api.get<List<Object?>>(
      'reports/exports',
      queryParameters: {'page': page, 'per_page': 20},
      decoder: (data) => (data as List).toList(),
    );
    return PageResult(
      (response.data ?? const []).map(ExportHistoryItem.fromJson).toList(),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<Uint8List> purchaseDocument(int id, String type) =>
      api.getBinary('pembelian-stok/$id/documents/$type');
}
