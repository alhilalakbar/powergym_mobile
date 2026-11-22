class PurchaseRequestSummaryModel {
  const PurchaseRequestSummaryModel({
    required this.id,
    required this.code,
    required this.status,
  });
  final int id;
  final String code, status;
  factory PurchaseRequestSummaryModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>() ?? const {};
    return PurchaseRequestSummaryModel(
      id: (map['id_permintaan'] as num?)?.toInt() ?? 0,
      code: '${map['kode_permintaan'] ?? ''}',
      status: '${map['status_permintaan'] ?? ''}',
    );
  }
}

class SupplierSummaryModel {
  const SupplierSummaryModel({
    required this.id,
    required this.code,
    required this.name,
    this.status,
  });
  final int id;
  final String code, name;
  final String? status;
  factory SupplierSummaryModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>() ?? const {};
    return SupplierSummaryModel(
      id: (map['id_supplier_produk'] as num?)?.toInt() ?? 0,
      code: '${map['kode_supplier_produk'] ?? ''}',
      name: '${map['nama_supplier'] ?? ''}',
      status: map['status_supplier'] as String?,
    );
  }
}

class StockPurchaseDetailModel {
  const StockPurchaseDetailModel({
    required this.id,
    required this.productId,
    required this.productCode,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
    required this.receivedQuantity,
    required this.remainingQuantity,
  });
  final int id, productId, quantity, receivedQuantity, remainingQuantity;
  final String productCode, productName, unitPrice, subtotal;
  factory StockPurchaseDetailModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>() ?? const {};
    final product = (map['produk'] as Map?)?.cast<String, dynamic>();
    return StockPurchaseDetailModel(
      id: (map['id_detail_pembelian_stok'] as num?)?.toInt() ?? 0,
      productId: (map['id_produk'] as num?)?.toInt() ?? 0,
      productCode: '${product?['kode_produk'] ?? ''}',
      productName:
          '${product?['nama_produk'] ?? 'Produk #${map['id_produk'] ?? ''}'}',
      quantity: (map['jumlah'] as num?)?.toInt() ?? 0,
      unitPrice: '${map['harga_beli_satuan'] ?? ''}',
      subtotal: '${map['subtotal'] ?? ''}',
      receivedQuantity: (map['jumlah_diterima'] as num?)?.toInt() ?? 0,
      remainingQuantity: (map['qty_tersisa'] as num?)?.toInt() ?? 0,
    );
  }
}

class PurchaseReceiptModel {
  const PurchaseReceiptModel({
    required this.id,
    required this.code,
    required this.date,
    required this.note,
  });
  final int id;
  final String code, date;
  final String? note;
  factory PurchaseReceiptModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>() ?? const {};
    return PurchaseReceiptModel(
      id: (map['id_penerimaan'] as num?)?.toInt() ?? 0,
      code: '${map['kode_penerimaan'] ?? ''}',
      date: '${map['tanggal_penerimaan'] ?? ''}',
      note: map['catatan'] as String?,
    );
  }
}

class StockPurchaseModel {
  const StockPurchaseModel({
    required this.id,
    required this.requestId,
    required this.request,
    required this.supplier,
    required this.code,
    required this.purchaseDate,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.total,
    required this.receiptStatus,
    required this.purchaseStatus,
    required this.details,
    this.paymentProofAvailable = false,
    this.supplierNoteAvailable = false,
    this.receipts = const [],
  });
  final int id, requestId;
  final PurchaseRequestSummaryModel? request;
  final SupplierSummaryModel? supplier;
  final String code, purchaseDate, paymentMethod, paymentStatus, total;
  final String receiptStatus, purchaseStatus;
  final List<StockPurchaseDetailModel> details;
  final bool paymentProofAvailable, supplierNoteAvailable;
  final List<PurchaseReceiptModel> receipts;
  factory StockPurchaseModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>() ?? const {};
    return StockPurchaseModel(
      id: (map['id_pembelian_stok'] as num?)?.toInt() ?? 0,
      requestId: (map['id_permintaan'] as num?)?.toInt() ?? 0,
      request: map['request'] == null
          ? null
          : PurchaseRequestSummaryModel.fromJson(map['request']),
      supplier: map['supplier'] == null
          ? null
          : SupplierSummaryModel.fromJson(map['supplier']),
      code: '${map['kode_pembelian'] ?? ''}',
      purchaseDate: '${map['tanggal_pembelian'] ?? ''}',
      paymentMethod: '${map['metode_pembayaran'] ?? ''}',
      paymentStatus: '${map['status_pembayaran'] ?? ''}',
      total: '${map['total_harga'] ?? ''}',
      receiptStatus: '${map['status_penerimaan'] ?? ''}',
      purchaseStatus: '${map['status_pembelian'] ?? ''}',
      details: ((map['details'] as List?) ?? const [])
          .map(StockPurchaseDetailModel.fromJson)
          .toList(growable: false),
      paymentProofAvailable: map['bukti_pembayaran'] == true,
      supplierNoteAvailable: map['bukti_nota'] == true,
      receipts: ((map['receipts'] as List?) ?? const [])
          .map(PurchaseReceiptModel.fromJson)
          .toList(growable: false),
    );
  }
}

class StockPurchaseDetailInput {
  const StockPurchaseDetailInput({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
  });
  final int productId, quantity;
  final String unitPrice;
  Map<String, dynamic> toJson() => {
    'id_produk': productId,
    'jumlah': quantity,
    'harga_beli_satuan': unitPrice,
  };
}
