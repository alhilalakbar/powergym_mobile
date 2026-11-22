class CategoryQuery {
  const CategoryQuery({this.page = 1, this.search = '', this.status = 'aktif'});
  final int page;
  final String search;
  final String status;
  Map<String, dynamic> get parameters => {
    'page': page,
    'per_page': 20,
    'status_kategori': status,
    if (search.trim().isNotEmpty) 'search': search.trim(),
  };
  @override
  bool operator ==(Object other) =>
      other is CategoryQuery &&
      other.page == page &&
      other.search == search &&
      other.status == status;
  @override
  int get hashCode => Object.hash(page, search, status);
}
