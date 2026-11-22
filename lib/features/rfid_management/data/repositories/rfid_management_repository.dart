import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/rfid_management/data/models/rfid_management_models.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';

class RfidManagementRepository {
  const RfidManagementRepository(this._api);
  final ApiClient _api;

  Future<RfidCardListResult> cards(int memberId, {int page = 1}) async {
    final response = await _api.get<List<Object?>>(
      'members/$memberId/rfid-cards',
      queryParameters: {'page': page, 'per_page': 20},
      decoder: (data) => (data as List).toList(growable: false),
    );
    return RfidCardListResult(
      (response.data ?? const []).map(RfidCardModel.fromJson).toList(),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<RfidCardModel> card(int id) async {
    final response = await _api.get<Object?>('rfid-cards/$id');
    return RfidCardModel.fromJson(response.data);
  }

  Future<RfidMemberResolution> resolve(String uid) async {
    final response = await _api.get<Object?>(
      'rfid-cards/resolve',
      queryParameters: {'uuid_kartu': uid},
    );
    return RfidMemberResolution.fromJson(response.data);
  }

  Future<RfidCardListResult> allCards({
    int page = 1,
    String search = '',
    String status = 'all',
  }) async {
    final response = await _api.get<List<Object?>>(
      'rfid-cards',
      queryParameters: {
        'page': page,
        'per_page': 20,
        'status_kartu': status,
        if (search.trim().isNotEmpty) 'search': search.trim(),
      },
      decoder: (data) => (data as List).toList(growable: false),
    );
    return RfidCardListResult(
      (response.data ?? const []).map(RfidCardModel.fromJson).toList(),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<RfidCardModel> registerOrReplace(int memberId, String uid) async {
    final response = await _api.post<Object?>(
      'members/$memberId/rfid-cards',
      data: {'uuid_kartu': uid},
    );
    final data = (response.data as Map?)?.cast<String, dynamic>();
    return RfidCardModel.fromJson(data?['card']);
  }
}
