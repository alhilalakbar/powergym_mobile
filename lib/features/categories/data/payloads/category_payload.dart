class CategoryPayload {
  const CategoryPayload({required this.name});
  final String name;
  Map<String, dynamic> toJson() => {'nama_kategori': name};
}
