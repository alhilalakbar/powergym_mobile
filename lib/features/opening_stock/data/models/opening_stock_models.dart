import 'package:powergym_mobile/features/products/data/models/product_model.dart';

class OpeningStockDetailModel {
  const OpeningStockDetailModel({
    required this.id,
    required this.productId,
    required this.product,
    required this.quantity,
    required this.unitCost,
    required this.subtotal,
    required this.remaining,
  });
  final int id, productId, quantity, remaining;
  final ProductModel? product;
  final String unitCost, subtotal;

  factory OpeningStockDetailModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>() ?? const {};
    final product = map['produk'] == null
        ? null
        : ProductModel.fromJson(map['produk']);
    return OpeningStockDetailModel(
      id: (map['id_detail_stok_awal'] as num?)?.toInt() ?? 0,
      productId: (map['id_produk'] as num?)?.toInt() ?? 0,
      product: product,
      quantity: (map['jumlah'] as num?)?.toInt() ?? 0,
      unitCost: '${map['harga_perolehan_satuan'] ?? 0}',
      subtotal: '${map['subtotal'] ?? 0}',
      remaining: (map['qty_tersisa'] as num?)?.toInt() ?? 0,
    );
  }
}

class OpeningStockModel {
  const OpeningStockModel({
    required this.id,
    required this.code,
    required this.status,
    required this.date,
    required this.note,
    required this.total,
    required this.details,
    this.userName,
  });
  final int id;
  final String code, status, date, note, total;
  final String? userName;
  final List<OpeningStockDetailModel> details;

  factory OpeningStockModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>() ?? const {};
    return OpeningStockModel(
      id: (map['id_stok_awal'] as num?)?.toInt() ?? 0,
      code: '${map['kode_stok_awal'] ?? ''}',
      status: '${map['status_stok_awal'] ?? 'draft'}',
      date: '${map['tanggal_pencatatan'] ?? ''}',
      note: '${map['catatan'] ?? ''}',
      total: '${map['total_nilai'] ?? 0}',
      userName: (map['pengguna'] as Map?)?['nama_lengkap'] as String?,
      details: ((map['details'] as List?) ?? const [])
          .map(OpeningStockDetailModel.fromJson)
          .toList(growable: false),
    );
  }
}
