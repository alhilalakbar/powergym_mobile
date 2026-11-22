class MemberStatusModel {
  const MemberStatusModel({
    required this.memberId,
    required this.code,
    required this.name,
    required this.memberStatus,
    required this.membership,
    required this.lastMembership,
    required this.rfid,
  });

  final int memberId;
  final String code;
  final String name;
  final String memberStatus;
  final MemberStatusMembership? membership;
  final MemberStatusLastMembership? lastMembership;
  final MemberStatusRfid rfid;

  factory MemberStatusModel.fromJson(Object? value) {
    final map = _map(value);
    return MemberStatusModel(
      memberId: _int(map['id_member']),
      code: _string(map['kode_member'], fallback: '—'),
      name: _string(map['nama_member'], fallback: '—'),
      memberStatus: _string(map['status_member']),
      membership: map['membership'] == null
          ? null
          : MemberStatusMembership.fromJson(map['membership']),
      lastMembership: map['last_membership'] == null
          ? null
          : MemberStatusLastMembership.fromJson(map['last_membership']),
      rfid: MemberStatusRfid.fromJson(map['rfid']),
    );
  }
}

class MemberStatusLastMembership {
  const MemberStatusLastMembership({
    required this.id,
    required this.packageName,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.paymentStatus,
  });

  final int id;
  final String? packageName;
  final String? startDate;
  final String? endDate;
  final String status;
  final String? paymentStatus;

  factory MemberStatusLastMembership.fromJson(Object? value) {
    final map = _map(value);
    return MemberStatusLastMembership(
      id: _int(map['id_membership']),
      packageName: _nullableString(map['nama_paket']),
      startDate: _nullableString(map['tanggal_mulai']),
      endDate: _nullableString(map['tanggal_berakhir']),
      status: _string(map['status_membership']),
      paymentStatus: _nullableString(map['status_pembayaran']),
    );
  }
}

class MemberStatusMembership {
  const MemberStatusMembership({
    required this.packageName,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.remainingDays,
  });

  final String? packageName;
  final String? startDate;
  final String? endDate;
  final String status;
  final int? remainingDays;

  factory MemberStatusMembership.fromJson(Object? value) {
    final map = _map(value);
    return MemberStatusMembership(
      packageName: _nullableString(map['nama_paket']),
      startDate: _nullableString(map['tanggal_mulai']),
      endDate: _nullableString(map['tanggal_berakhir']),
      status: _string(map['status_membership']),
      remainingDays: map['sisa_hari'] == null ? null : _int(map['sisa_hari']),
    );
  }
}

class MemberStatusRfid {
  const MemberStatusRfid({required this.registered, required this.status});

  final bool registered;
  final String? status;

  factory MemberStatusRfid.fromJson(Object? value) {
    final map = _map(value);
    return MemberStatusRfid(
      registered: map['terdaftar'] == true,
      status: _nullableString(map['status_kartu']),
    );
  }
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? value.cast<String, dynamic>() : <String, dynamic>{};

int _int(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

String _string(Object? value, {String fallback = ''}) =>
    value == null ? fallback : '$value';

String? _nullableString(Object? value) => value?.toString();
