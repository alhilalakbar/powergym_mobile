class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.status,
  });
  final int id;
  final String name;
  final String status;
  factory CategoryModel.fromJson(Object? value) {
    final map = (value as Map).cast<String, dynamic>();
    return CategoryModel(
      id: (map['id_kategori_produk'] as num).toInt(),
      name: map['nama_kategori'] as String,
      status: map['status_kategori'] as String? ?? 'aktif',
    );
  }
}
