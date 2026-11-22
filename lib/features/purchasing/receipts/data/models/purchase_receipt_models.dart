class PurchaseReceiptDetailModel {
  const PurchaseReceiptDetailModel({
    required this.id,
    required this.purchaseDetailId,
    required this.productId,
    required this.productCode,
    required this.productName,
    required this.quantity,
    required this.remainingBatch,
  });
  final int id, purchaseDetailId, productId, quantity, remainingBatch;
  final String productCode, productName;
  factory PurchaseReceiptDetailModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>() ?? const {};
    final product = (map['produk'] as Map?)?.cast<String, dynamic>();
    return PurchaseReceiptDetailModel(
      id: (map['id_detail_penerimaan'] as num?)?.toInt() ?? 0,
      purchaseDetailId: (map['id_detail_pembelian_stok'] as num?)?.toInt() ?? 0,
      productId: (product?['id_produk'] as num?)?.toInt() ?? 0,
      productCode: '${product?['kode_produk'] ?? ''}',
      productName: '${product?['nama_produk'] ?? 'Produk'}',
      quantity: (map['jumlah'] as num?)?.toInt() ?? 0,
      remainingBatch: (map['qty_tersisa'] as num?)?.toInt() ?? 0,
    );
  }
}

class PurchaseReceiptModel {
  const PurchaseReceiptModel({
    required this.id,
    required this.code,
    required this.purchaseId,
    required this.purchaseCode,
    required this.supplier,
    required this.supplierCode,
    required this.receiverName,
    required this.date,
    required this.note,
    required this.details,
  });
  final int id, purchaseId;
  final String code, purchaseCode, supplier, supplierCode, receiverName, date;
  final String? note;
  final List<PurchaseReceiptDetailModel> details;
  factory PurchaseReceiptModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>() ?? const {};
    final purchase = (map['purchase'] as Map?)?.cast<String, dynamic>();
    final supplier = (purchase?['supplier'] as Map?)?.cast<String, dynamic>();
    final receiver = (map['penerima'] as Map?)?.cast<String, dynamic>();
    return PurchaseReceiptModel(
      id: (map['id_penerimaan'] as num?)?.toInt() ?? 0,
      code: '${map['kode_penerimaan'] ?? ''}',
      purchaseId:
          (map['id_pembelian_stok'] as num?)?.toInt() ??
          (purchase?['id_pembelian_stok'] as num?)?.toInt() ??
          0,
      purchaseCode: '${purchase?['kode_pembelian'] ?? ''}',
      supplier: '${supplier?['nama_supplier'] ?? 'Tidak tersedia'}',
      supplierCode: '${supplier?['kode_supplier_produk'] ?? ''}',
      receiverName: '${receiver?['nama_penerima'] ?? 'Tidak tersedia'}',
      date: '${map['tanggal_penerimaan'] ?? ''}',
      note: map['catatan'] as String?,
      details: ((map['details'] as List?) ?? const [])
          .map(PurchaseReceiptDetailModel.fromJson)
          .toList(growable: false),
    );
  }
  int get productTypeCount => details.length;
  int get totalQuantity =>
      details.fold(0, (sum, detail) => sum + detail.quantity);
}
