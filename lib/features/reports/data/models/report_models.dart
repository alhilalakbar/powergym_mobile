import 'package:powergym_mobile/shared/models/pagination.dart';

Map<String, dynamic> reportMap(Object? value) =>
    value is Map ? value.cast<String, dynamic>() : <String, dynamic>{};

String reportText(Object? value) => value?.toString() ?? '—';
int reportInt(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
double? reportNumber(Object? value) => value == null
    ? null
    : value is num
    ? value.toDouble()
    : double.tryParse('$value');

class ReportPeriodInfo {
  const ReportPeriodInfo(this.start, this.end, this.timezone);
  final String start, end;
  final String? timezone;
  factory ReportPeriodInfo.fromJson(Object? value) {
    final map = reportMap(value);
    return ReportPeriodInfo(
      reportText(map['start']),
      reportText(map['end']),
      map['timezone']?.toString(),
    );
  }
}

class ReportSummary {
  const ReportSummary({required this.period, required this.values});
  final ReportPeriodInfo? period;
  final Map<String, dynamic> values;
  factory ReportSummary.fromJson(Object? value) {
    final map = reportMap(value);
    return ReportSummary(
      period: map['period'] == null
          ? null
          : ReportPeriodInfo.fromJson(map['period']),
      values: map,
    );
  }
  double? number(String key) => reportNumber(values[key]);
  int integer(String key) => reportInt(values[key]);
  bool get hppComplete => values['hpp_complete'] == true;
}

class ReportTrend {
  const ReportTrend(this.period, this.values);
  final String period;
  final Map<String, dynamic> values;
  factory ReportTrend.fromJson(Object? value) {
    final map = reportMap(value);
    return ReportTrend(reportText(map['period']), map);
  }
  double? number(String key) => reportNumber(values[key]);
}

class ReportComparison {
  const ReportComparison(this.values);
  final Map<String, dynamic> values;
  factory ReportComparison.fromJson(Object? value) =>
      ReportComparison(reportMap(value));
  String get period => reportText(values['period']);
  String get direction => reportText(values['direction']);
  double? number(String key) => reportNumber(values[key]);
}

class ReportTransaction {
  const ReportTransaction(this.values);
  final Map<String, dynamic> values;
  factory ReportTransaction.fromJson(Object? value) =>
      ReportTransaction(reportMap(value));
  int get id => reportInt(values['id']);
  String get code => reportText(values['code']);
  String get amount => reportText(values['amount']);
  String get method => reportText(values['method']);
  String get status => reportText(values['status']);
  String get paidAt => reportText(values['paid_at']);
  String get memberName => reportText(values['member_name']);
}

class ReportModuleData {
  const ReportModuleData({
    required this.summary,
    required this.sections,
    required this.rows,
    required this.meta,
  });
  final Map<String, dynamic> summary;
  final Map<String, List<Map<String, dynamic>>> sections;
  final List<Map<String, dynamic>> rows;
  final PaginationMeta meta;
  factory ReportModuleData.fromJson(
    Object? value,
    Object? meta, {
    String rowKey = 'data',
  }) {
    final map = reportMap(value);
    List<Map<String, dynamic>> list(String key) =>
        ((map[key] as List?) ?? const [])
            .whereType<Map>()
            .map((item) => item.cast<String, dynamic>())
            .toList();
    return ReportModuleData(
      summary: reportMap(map['summary']),
      sections: {
        for (final key in [
          'distribution',
          'daily',
          'busy_hours',
          'top_members',
        ])
          key: list(key),
      },
      rows: list(rowKey),
      meta: PaginationMeta.fromJson(meta),
    );
  }
}

class PurchasingReport {
  const PurchasingReport(this.values);
  final Map<String, dynamic> values;
  factory PurchasingReport.fromJson(Object? value) =>
      PurchasingReport(reportMap(value));
  int get id => reportInt(values['id_pembelian_stok']);
  String get code => reportText(values['kode_pembelian']);
  String get date => reportText(values['tanggal_pembelian']);
  String get total => reportText(values['total_harga']);
  String get paymentStatus => reportText(values['status_pembayaran']);
  String get receiptStatus => reportText(values['status_penerimaan']);
  String get purchaseStatus => reportText(values['status_pembelian']);
  String get supplier => reportText(
    reportMap(values['supplier'])['nama_supplier'] ??
        reportMap(values['supplier'])['name'],
  );
  String get requestCode => reportText(
    reportMap(values['request'])['kode_permintaan'] ??
        reportMap(values['request'])['code'],
  );
  String get paymentMethod => reportText(values['metode_pembayaran']);
  bool get hasPaymentProof => values['bukti_pembayaran'] == true;
  bool get hasSupplierNote => values['bukti_nota'] == true;
  List<Map<String, dynamic>> get details =>
      ((values['details'] as List?) ?? const [])
          .whereType<Map>()
          .map((item) => item.cast<String, dynamic>())
          .toList();
  List<Map<String, dynamic>> get receipts =>
      ((values['receipts'] as List?) ?? const [])
          .whereType<Map>()
          .map((item) => item.cast<String, dynamic>())
          .toList();
}

class ExportHistoryItem {
  const ExportHistoryItem({
    required this.id,
    required this.owner,
    required this.format,
    required this.category,
    required this.module,
    required this.exportedAt,
    this.periodStart,
    this.periodEnd,
  });

  final int id;
  final String owner, format, category, module, exportedAt;
  final String? periodStart, periodEnd;

  factory ExportHistoryItem.fromJson(Object? value) {
    final map = reportMap(value);
    final period = reportMap(map['period']);
    final kategori = reportMap(map['category']);
    return ExportHistoryItem(
      id: reportInt(map['id']),
      owner: reportText(map['owner'] ?? map['pengguna']?['nama_lengkap']),
      format: reportText(map['format']),
      category: reportText(kategori['value'] ?? map['category']),
      module: reportText(kategori['module'] ?? map['module']),
      exportedAt: reportText(map['exported_at'] ?? map['created_at']),
      periodStart: period['start']?.toString(),
      periodEnd: period['end']?.toString(),
    );
  }
}
