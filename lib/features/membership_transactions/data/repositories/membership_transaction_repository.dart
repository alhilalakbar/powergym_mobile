import 'dart:typed_data';

import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/packages/data/models/membership_package_model.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';

class MembershipTransactionRepository {
  const MembershipTransactionRepository(this._api);
  final ApiClient _api;

  Future<RfidMemberResolution> resolveMemberByRfid(String uid) async {
    final response = await _api.get<Object?>(
      'rfid-cards/resolve',
      queryParameters: {'uuid_kartu': uid},
    );
    return RfidMemberResolution.fromJson(response.data);
  }

  Future<PageResult<MembershipModel>> memberships({
    int page = 1,
    int? memberId,
    String? status,
  }) => _membershipPage(
    'memberships',
    page: page,
    queryParameters: {
      ...?memberId == null ? null : {'id_member': memberId},
      ...?status == null ? null : {'status_membership': status},
    },
  );

  Future<MembershipModel> membership(int id) =>
      _get('memberships/$id', MembershipModel.fromJson);

  Future<PageResult<MembershipModel>> memberMemberships(
    int memberId, {
    int page = 1,
  }) => _membershipPage('members/$memberId/memberships', page: page);

  Future<MembershipModel> createMembership({
    required int memberId,
    required int packageId,
  }) => _save('memberships', {
    'id_member': memberId,
    'id_paket_membership': packageId,
  }, MembershipModel.fromJson);

  Future<PageResult<MembershipPaymentModel>> payments({
    int page = 1,
    int? memberId,
    String? status,
    String? method,
    String? search,
    String lifecycle = 'berjalan',
  }) => _paymentPage(
    'payments',
    page: page,
    queryParameters: {
      'lifecycle': lifecycle,
      ...?memberId == null ? null : {'id_member': memberId},
      ...?status == null ? null : {'status_pembayaran': status},
      ...?method == null ? null : {'metode_pembayaran': method},
      if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
    },
  );

  Future<MembershipPaymentModel> payment(int id) =>
      _get('payments/$id', MembershipPaymentModel.fromJson);

  Future<PageResult<MembershipPaymentModel>> memberPayments(
    int memberId, {
    int page = 1,
  }) => _paymentPage('members/$memberId/payments', page: page);

  Future<MembershipPaymentModel> createPayment({
    required int membershipId,
    required String method,
  }) => _save('payments', {
    'id_membership': membershipId,
    'metode_pembayaran': method,
  }, MembershipPaymentModel.fromJson);

  Future<MembershipPaymentModel> uploadProof(
    int id, {
    required String filePath,
  }) async {
    final response = await _api.postMultipart<Object?>(
      'payments/$id/proof',
      field: 'bukti_pembayaran',
      filePath: filePath,
    );
    return MembershipPaymentModel.fromJson(response.data);
  }

  Future<Uint8List> paymentProof(int id) =>
      _api.getBinary('reports/payment-proofs/membership/$id');

  Future<MembershipPaymentModel> confirmPayment(int id) =>
      _action('payments/$id/confirm');

  Future<MembershipPaymentModel> cancelPayment(int id) =>
      _action('payments/$id/cancel');

  Future<PageResult<MembershipPackageModel>> cashierMembershipPackages({
    int page = 1,
    String? search,
  }) async {
    final response = await _api.get<List<Object?>>(
      'cashier/membership-packages',
      queryParameters: {
        'page': page,
        'per_page': 20,
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
      },
      decoder: _listDecoder,
    );
    return PageResult(
      (response.data ?? const []).map(MembershipPackageModel.fromJson).toList(),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<PageResult<MembershipModel>> _membershipPage(
    String path, {
    required int page,
    Map<String, dynamic> queryParameters = const {},
  }) async {
    final response = await _api.get<List<Object?>>(
      path,
      queryParameters: {'page': page, 'per_page': 20, ...queryParameters},
      decoder: _listDecoder,
    );
    return PageResult(
      (response.data ?? const []).map(MembershipModel.fromJson).toList(),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<PageResult<MembershipPaymentModel>> _paymentPage(
    String path, {
    required int page,
    Map<String, dynamic> queryParameters = const {},
  }) async {
    final response = await _api.get<List<Object?>>(
      path,
      queryParameters: {'page': page, 'per_page': 20, ...queryParameters},
      decoder: _listDecoder,
    );
    return PageResult(
      (response.data ?? const []).map(MembershipPaymentModel.fromJson).toList(),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<T> _get<T>(String path, T Function(Object?) decoder) async {
    final response = await _api.get<Object?>(path);
    if (response.data == null) {
      throw StateError('Membership transaction response tidak memiliki data.');
    }
    return decoder(response.data);
  }

  Future<T> _save<T>(
    String path,
    Map<String, dynamic> data,
    T Function(Object?) decoder,
  ) async {
    final response = await _api.post<Object?>(path, data: data);
    if (response.data == null) {
      throw StateError('Membership transaction response tidak memiliki data.');
    }
    return decoder(response.data);
  }

  Future<MembershipPaymentModel> _action(String path) async {
    final response = await _api.post<Object?>(path);
    if (response.data == null) {
      throw StateError('Payment response tidak memiliki data.');
    }
    return MembershipPaymentModel.fromJson(response.data);
  }
}

List<Object?> _listDecoder(Object? data) =>
    (data as List).toList(growable: false);
