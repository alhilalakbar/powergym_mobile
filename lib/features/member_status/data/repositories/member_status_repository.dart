import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/features/member_status/data/models/member_status_models.dart';

class MemberStatusRepository {
  const MemberStatusRepository(this._api);

  final ApiClient _api;

  Future<MemberStatusModel> resolve(String uid) async {
    final response = await _api.get<Object?>(
      'member-status',
      queryParameters: {'uuid_kartu': uid},
    );
    if (response.data == null) {
      throw StateError('Status member tidak tersedia.');
    }
    return MemberStatusModel.fromJson(response.data);
  }
}
