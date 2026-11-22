class SupplierModel {
  const SupplierModel({
    required this.id,
    required this.code,
    required this.name,
    required this.phone,
    required this.address,
    required this.status,
  });
  final int id;
  final String code, name, status;
  final String? phone, address;
  factory SupplierModel.fromJson(Object? value) {
    final map = (value as Map).cast<String, dynamic>();
    return SupplierModel(
      id: (map['id_supplier_produk'] as num).toInt(),
      code: map['kode_supplier_produk'] as String,
      name: map['nama_supplier'] as String,
      phone: map['nomor_telepon'] as String?,
      address: map['alamat_supplier'] as String?,
      status: map['status_supplier'] as String,
    );
  }
}
