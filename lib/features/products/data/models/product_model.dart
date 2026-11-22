class ProductModel {
  const ProductModel({
    required this.id,
    required this.categoryId,
    this.categoryName,
    required this.code,
    required this.name,
    required this.price,
    required this.stock,
    required this.minimumStock,
    required this.status,
  });
  final int id, categoryId, stock, minimumStock;
  final String? categoryName;
  final String code, name, price, status;
  factory ProductModel.fromJson(Object? value) {
    final map = (value as Map).cast<String, dynamic>();
    return ProductModel(
      id: (map['id_produk'] as num).toInt(),
      categoryId: (map['id_kategori_produk'] as num).toInt(),
      categoryName: (map['kategori'] as Map?)?['nama_kategori'] as String?,
      code: map['kode_produk'] as String,
      name: map['nama_produk'] as String,
      price: '${map['harga']}',
      stock: (map['stok'] as num).toInt(),
      minimumStock: (map['stok_minimum'] as num).toInt(),
      status: map['status_produk'] as String,
    );
  }
}
