class ProductQuery {
  const ProductQuery({
    this.page = 1,
    this.search = '',
    this.categoryId,
    this.status = 'aktif',
  });
  final int page;
  final String search;
  final int? categoryId;
  final String status;
  Map<String, dynamic> get parameters => {
    'page': page,
    'per_page': 20,
    'status_produk': status,
    if (categoryId != null) 'id_kategori_produk': categoryId,
    if (search.trim().isNotEmpty) 'search': search.trim(),
  };
  @override
  bool operator ==(Object other) =>
      other is ProductQuery &&
      other.page == page &&
      other.search == search &&
      other.categoryId == categoryId &&
      other.status == status;
  @override
  int get hashCode => Object.hash(page, search, categoryId, status);
}
