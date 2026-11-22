class SupplierPayload {
  const SupplierPayload({
    required this.name,
    this.phone,
    this.address,
    required this.status,
  });
  final String name, status;
  final String? phone, address;
  Map<String, dynamic> toJson() => {
    'nama_supplier': name,
    'nomor_telepon': phone,
    'alamat_supplier': address,
    'status_supplier': status,
  };
}
