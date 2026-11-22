import 'package:powergym_mobile/features/products/data/models/product_model.dart';

class PurchaseRequestDetailModel {
  const PurchaseRequestDetailModel({
    required this.id,
    required this.productId,
    required this.product,
    required this.requested,
    required this.approved,
    required this.ordered,
    required this.remaining,
    required this.note,
  });

  final int id, productId, requested, ordered, remaining;
  final ProductModel? product;
  final int? approved;
  final String note;

  factory PurchaseRequestDetailModel.fromJson(Object? value) {
    final map = (value as Map).cast<String, dynamic>();
    return PurchaseRequestDetailModel(
      id: (map['id_detail_permintaan'] as num).toInt(),
      productId: (map['id_produk'] as num).toInt(),
      product: map['produk'] == null
          ? null
          : ProductModel.fromJson(map['produk']),
      requested: (map['jumlah_diminta'] as num).toInt(),
      approved: (map['jumlah_disetujui'] as num?)?.toInt(),
      ordered: (map['jumlah_sudah_dipesan'] as num?)?.toInt() ?? 0,
      remaining: (map['jumlah_tersisa'] as num?)?.toInt() ?? 0,
      note: map['catatan'] as String? ?? '',
    );
  }
}

class PurchaseRequestModel {
  const PurchaseRequestModel({
    required this.id,
    required this.code,
    required this.date,
    required this.status,
    required this.reason,
    required this.note,
    required this.details,
    this.approvedAt,
    this.applicant,
    this.approver,
  });

  final int id;
  final String code, date, status, reason, note;
  final String? approvedAt, applicant, approver;
  final List<PurchaseRequestDetailModel> details;

  factory PurchaseRequestModel.fromJson(Object? value) {
    final map = (value as Map).cast<String, dynamic>();
    String? person(Object? value) =>
        (value as Map?)?['nama_lengkap'] as String?;
    return PurchaseRequestModel(
      id: (map['id_permintaan'] as num).toInt(),
      code: map['kode_permintaan'] as String,
      date: '${map['tanggal_permintaan']}',
      status: map['status_permintaan'] as String,
      reason: map['alasan'] as String? ?? '',
      note: map['catatan'] as String? ?? '',
      approvedAt: map['tanggal_persetujuan'] == null
          ? null
          : '${map['tanggal_persetujuan']}',
      applicant: person(map['pengaju']),
      approver: person(map['penyetuju']),
      details: ((map['details'] as List?) ?? const [])
          .map(PurchaseRequestDetailModel.fromJson)
          .toList(growable: false),
    );
  }
}
