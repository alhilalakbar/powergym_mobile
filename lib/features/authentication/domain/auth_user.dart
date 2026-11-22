class AuthUser {
  const AuthUser({
    required this.idPengguna,
    required this.username,
    required this.namaLengkap,
    required this.email,
    required this.roleId,
    required this.roleName,
    this.mustChangePassword = false,
  });

  final int idPengguna;
  final String username;
  final String namaLengkap;
  final String? email;
  final int roleId;
  final String roleName;
  final bool mustChangePassword;

  bool get isOwner => roleName == 'Owner';
  bool get isAdmin => roleName == 'Admin';
  bool get isKasir => roleName == 'Kasir';
  bool get hasKnownRole => isOwner || isAdmin || isKasir;
}
