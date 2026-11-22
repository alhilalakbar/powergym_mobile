import 'package:powergym_mobile/features/packages/data/models/membership_package_model.dart';
import 'package:powergym_mobile/features/members/data/models/member_models.dart';

class RfidMemberResolution {
  const RfidMemberResolution({
    required this.memberId,
    required this.memberCode,
    required this.memberName,
    required this.registrationDate,
    required this.memberStatus,
    required this.cardId,
    required this.uid,
    required this.cardStatus,
  });

  final int memberId;
  final String memberCode;
  final String memberName;
  final String registrationDate;
  final String memberStatus;
  final int cardId;
  final String uid;
  final String cardStatus;

  factory RfidMemberResolution.fromJson(Object? value) {
    final map = _map(value);
    return RfidMemberResolution(
      memberId: _int(map['id_member']),
      memberCode: _string(map['kode_member']),
      memberName: _string(map['nama_member']),
      registrationDate: _string(map['tanggal_daftar']),
      memberStatus: _string(map['status_member']),
      cardId: _int(map['id_rfid_cards']),
      uid: _string(map['uuid_kartu']),
      cardStatus: _string(map['status_kartu']),
    );
  }
}

class MembershipModel {
  const MembershipModel({
    required this.id,
    required this.memberId,
    required this.packageId,
    required this.packagePriceSnapshot,
    required this.packageDurationSnapshot,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.member,
    this.package,
    this.payment,
  });

  final int id;
  final int memberId;
  final int packageId;
  final String packagePriceSnapshot;
  final int? packageDurationSnapshot;
  final String? startDate;
  final String? endDate;
  final String? status;
  final MemberModel? member;
  final MembershipPackageModel? package;
  final MembershipPaymentModel? payment;

  factory MembershipModel.fromJson(Object? value) {
    final map = _map(value);
    return MembershipModel(
      id: _int(map['id_membership']),
      memberId: _int(map['id_member']),
      packageId: _int(map['id_paket_membership']),
      packagePriceSnapshot: _string(map['harga_paket_snapshot']),
      packageDurationSnapshot: _nullableInt(map['durasi_paket_snapshot']),
      startDate: _nullableString(map['tanggal_mulai']),
      endDate: _nullableString(map['tanggal_berakhir']),
      status: _nullableString(map['status_membership']),
      member: map['member'] == null
          ? null
          : MemberModel.fromJson(map['member']),
      package: map['paket'] == null
          ? null
          : MembershipPackageModel.fromJson(map['paket']),
      payment: map['pembayaran'] == null
          ? null
          : MembershipPaymentModel.fromJson(map['pembayaran']),
    );
  }
}

class MembershipPaymentModel {
  const MembershipPaymentModel({
    required this.id,
    required this.membershipId,
    required this.userId,
    required this.code,
    required this.paymentDate,
    required this.amount,
    required this.method,
    required this.status,
    required this.successfulAt,
    required this.proofAvailable,
    this.membership,
  });

  final int id;
  final int membershipId;
  final int userId;
  final String code;
  final String? paymentDate;
  final String amount;
  final String method;
  final String? status;
  final String? successfulAt;
  final bool proofAvailable;
  final MembershipModel? membership;

  factory MembershipPaymentModel.fromJson(Object? value) {
    final map = _map(value);
    return MembershipPaymentModel(
      id: _int(map['id_pembayaran_membership']),
      membershipId: _int(map['id_membership']),
      userId: _int(map['id_pengguna']),
      code: _string(map['kode_pembayaran_membership']),
      paymentDate: _nullableString(map['tanggal_pembayaran']),
      amount: _string(map['jumlah_pembayaran']),
      method: _string(map['metode_pembayaran']),
      status: _nullableString(map['status_pembayaran']),
      successfulAt: _nullableString(map['waktu_pembayaran_berhasil']),
      proofAvailable: map['bukti_pembayaran'] == true,
      membership: map['membership'] == null
          ? null
          : MembershipModel.fromJson(map['membership']),
    );
  }
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? value.cast<String, dynamic>() : <String, dynamic>{};

int _int(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

int? _nullableInt(Object? value) => value == null ? null : _int(value);

String _string(Object? value) => '${value ?? ''}';

String? _nullableString(Object? value) => value?.toString();
