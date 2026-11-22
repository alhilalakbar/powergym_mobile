class ProductPayload {
  const ProductPayload({
    required this.categoryId,
    required this.name,
    required this.price,
    required this.minimumStock,
    required this.status,
  });
  final int categoryId, minimumStock;
  final String name, status;
  final double price;
  Map<String, dynamic> toJson() => {
    'id_kategori_produk': categoryId,
    'nama_produk': name,
    'harga': price,
    'stok_minimum': minimumStock,
    'status_produk': status,
  };
}
