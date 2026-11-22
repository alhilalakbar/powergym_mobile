import 'package:powergym_mobile/shared/models/pagination.dart';

class MemberCheckinPreviewModel {
  const MemberCheckinPreviewModel({
    required this.eligible,
    required this.card,
    required this.member,
    required this.membership,
    this.lastCheckin,
  });
  final bool eligible;
  final RfidCardPreview card;
  final MemberPreview member;
  final MembershipPreview membership;
  final String? lastCheckin;

  factory MemberCheckinPreviewModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>();
    if (map == null)
      throw const FormatException('Preview check-in tidak valid.');
    final last = (map['last_checkin'] as Map?)?.cast<String, dynamic>();
    return MemberCheckinPreviewModel(
      eligible: map['eligible'] == true,
      card: RfidCardPreview.fromJson(map['card']),
      member: MemberPreview.fromJson(map['member']),
      membership: MembershipPreview.fromJson(map['membership']),
      lastCheckin: last?['tanggal_checkin']?.toString(),
    );
  }
}

class RfidCardPreview {
  const RfidCardPreview({
    required this.id,
    required this.uid,
    required this.status,
  });
  final int id;
  final String uid;
  final String status;
  factory RfidCardPreview.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>();
    if (map == null)
      throw const FormatException('Data kartu RFID tidak valid.');
    return RfidCardPreview(
      id: (map['id_rfid_cards'] as num?)?.toInt() ?? 0,
      uid: '${map['uuid_kartu'] ?? ''}',
      status: '${map['status_kartu'] ?? ''}',
    );
  }
}

class MemberPreview {
  const MemberPreview({
    required this.id,
    required this.code,
    required this.name,
    required this.status,
  });
  final int id;
  final String code;
  final String name;
  final String status;
  factory MemberPreview.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>();
    if (map == null) throw const FormatException('Data member tidak valid.');
    return MemberPreview(
      id: (map['id_member'] as num?)?.toInt() ?? 0,
      code: '${map['kode_member'] ?? ''}',
      name: '${map['nama_member'] ?? ''}',
      status: '${map['status_member'] ?? ''}',
    );
  }
}

class MembershipPreview {
  const MembershipPreview({
    required this.id,
    required this.status,
    this.startDate,
    this.endDate,
  });
  final int id;
  final String status;
  final String? startDate;
  final String? endDate;
  factory MembershipPreview.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>();
    if (map == null)
      throw const FormatException('Data membership tidak valid.');
    return MembershipPreview(
      id: (map['id_membership'] as num?)?.toInt() ?? 0,
      status: '${map['status_membership'] ?? ''}',
      startDate: map['tanggal_mulai']?.toString(),
      endDate: map['tanggal_berakhir']?.toString(),
    );
  }
}

class MemberCheckinModel {
  const MemberCheckinModel({
    required this.id,
    required this.code,
    required this.memberId,
    required this.cardId,
    this.checkedInAt,
  });
  final int id;
  final String code;
  final int memberId;
  final int cardId;
  final String? checkedInAt;
  factory MemberCheckinModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>();
    if (map == null) throw const FormatException('Hasil check-in tidak valid.');
    return MemberCheckinModel(
      id: (map['id_member_checkins'] as num?)?.toInt() ?? 0,
      code: '${map['kode_member_checkins'] ?? ''}',
      memberId: (map['id_member'] as num?)?.toInt() ?? 0,
      cardId: (map['id_rfid_cards'] as num?)?.toInt() ?? 0,
      checkedInAt: map['tanggal_checkin']?.toString(),
    );
  }
}

class MemberCheckinHistoryModel {
  const MemberCheckinHistoryModel({
    required this.id,
    required this.code,
    required this.operatorId,
    required this.memberId,
    required this.cardId,
    this.checkedInAt,
    this.memberName,
    this.uid,
    this.operatorName,
  });
  final int id;
  final String code;
  final int operatorId;
  final int memberId;
  final int cardId;
  final String? checkedInAt;
  final String? memberName;
  final String? uid;
  final String? operatorName;
  factory MemberCheckinHistoryModel.fromJson(Object? value) {
    final map = (value as Map?)?.cast<String, dynamic>();
    if (map == null)
      throw const FormatException('Riwayat check-in tidak valid.');
    final member = (map['member'] as Map?)?.cast<String, dynamic>();
    final card = (map['rfid_card'] as Map?)?.cast<String, dynamic>();
    final operator = (map['pengguna'] as Map?)?.cast<String, dynamic>();
    return MemberCheckinHistoryModel(
      id: (map['id_member_checkins'] as num?)?.toInt() ?? 0,
      code: '${map['kode_member_checkins'] ?? ''}',
      operatorId: (map['id_pengguna'] as num?)?.toInt() ?? 0,
      memberId: (map['id_member'] as num?)?.toInt() ?? 0,
      cardId: (map['id_rfid_cards'] as num?)?.toInt() ?? 0,
      checkedInAt: map['tanggal_checkin']?.toString(),
      memberName: member?['nama_member']?.toString(),
      uid: card?['uuid_kartu']?.toString(),
      operatorName: operator?['nama_lengkap']?.toString(),
    );
  }
}

class MemberCheckinHistoryResult {
  const MemberCheckinHistoryResult(this.items, this.meta);
  final List<MemberCheckinHistoryModel> items;
  final PaginationMeta meta;
}
