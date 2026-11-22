import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/packages/data/models/membership_package_model.dart';
import 'package:powergym_mobile/features/packages/data/payloads/membership_package_payload.dart';
import 'package:powergym_mobile/features/packages/data/queries/membership_package_query.dart';

class MembershipPackageRepository {
  const MembershipPackageRepository(this._api);
  final ApiClient _api;

  Future<PageResult<MembershipPackageModel>> membershipPackages(MembershipPackageQuery query) =>
      _list('paket-membership', query.parameters, MembershipPackageModel.fromJson);
  Future<MembershipPackageModel> membershipPackage(int id) =>
      _get('paket-membership/$id', MembershipPackageModel.fromJson);
  Future<MembershipPackageModel> createMembershipPackage(MembershipPackagePayload payload) =>
      _save('paket-membership', payload.toJson(), MembershipPackageModel.fromJson);
  Future<MembershipPackageModel> updateMembershipPackage(int id, MembershipPackagePayload payload) =>
      _save('paket-membership/$id', payload.toJson(), MembershipPackageModel.fromJson, put: true);
  Future<void> deactivateMembershipPackage(int id) => _action('paket-membership/$id/deactivate');

  Future<PageResult<T>> _list<T>(String path, Map<String, dynamic> query, T Function(Object?) decode) async {
    final response = await _api.get<List<Object?>>(
      path,
      queryParameters: query,
      decoder: (data) => (data as List).toList(growable: false),
    );
    return PageResult(
      (response.data ?? const []).map(decode).toList(growable: false),
      PaginationMeta.fromJson(response.meta),
    );
  }
  Future<T> _get<T>(String path, T Function(Object?) decode) async {
    final response = await _api.get<T>(path, decoder: decode);
    if (response.data == null) throw StateError('Package response tidak memiliki data.');
    return response.data!;
  }
  Future<T> _save<T>(String path, Map<String, dynamic> data, T Function(Object?) decode, {bool put = false}) async {
    final response = put ? await _api.put<T>(path, data: data, decoder: decode) : await _api.post<T>(path, data: data, decoder: decode);
    if (response.data == null) throw StateError('Package response tidak memiliki data.');
    return response.data!;
  }
  Future<void> _action(String path) async => _api.post<Object?>(path);
}
