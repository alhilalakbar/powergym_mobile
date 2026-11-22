import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/members/data/models/member_models.dart';

class MemberRepository {
  const MemberRepository(this._api);

  final ApiClient _api;

  Future<PageResult<MemberModel>> members({
    int page = 1,
    String? search,
    String status = 'aktif',
  }) async {
    final response = await _api.get<List<Object?>>(
      'members',
      queryParameters: {
        'page': page,
        'per_page': 20,
        'status_member': status,
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
      },
      decoder: (data) => (data as List).toList(growable: false),
    );
    return PageResult(
      (response.data ?? const [])
          .map(MemberModel.fromJson)
          .toList(growable: false),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<MemberModel> member(int id) async {
    final response = await _api.get<MemberModel>(
      'members/$id',
      decoder: MemberModel.fromJson,
    );
    if (response.data == null)
      throw StateError('Member response tidak memiliki data.');
    return response.data!;
  }

  Future<MemberModel> createMember(String name) => _save('members', name);

  Future<MemberModel> updateMember(int id, String name) =>
      _save('members/$id', name, put: true);

  Future<MemberModel> _save(
    String path,
    String name, {
    bool put = false,
  }) async {
    final response = put
        ? await _api.put<MemberModel>(
            path,
            data: {'nama_member': name},
            decoder: MemberModel.fromJson,
          )
        : await _api.post<MemberModel>(
            path,
            data: {'nama_member': name},
            decoder: MemberModel.fromJson,
          );
    if (response.data == null)
      throw StateError('Member response tidak memiliki data.');
    return response.data!;
  }

  Future<void> deactivateMember(int id) async {
    await _api.post<Object?>('members/$id/deactivate');
  }
}
