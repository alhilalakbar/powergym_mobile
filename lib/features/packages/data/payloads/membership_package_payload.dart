class MembershipPackagePayload {
  const MembershipPackagePayload({
    required this.name,
    required this.duration,
    required this.price,
    required this.status,
  });
  final String name, status;
  final int duration;
  final double price;
  Map<String, dynamic> toJson() => {
    'nama_paket_membership': name,
    'durasi': duration,
    'harga': price,
    'status_paket': status,
  };
}
