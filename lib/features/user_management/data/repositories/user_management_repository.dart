import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/user_management/data/models/user_management_models.dart';

class UserManagementRepository {
  const UserManagementRepository(this._api);
  final ApiClient _api;

  Future<PageResult<UserModel>> users({
    int page = 1,
    String search = '',
  }) async {
    final response = await _api.get<List<Object?>>(
      'pengguna',
      queryParameters: {
        'page': page,
        'per_page': 20,
        if (search.trim().isNotEmpty) 'search': search.trim(),
      },
      decoder: (data) => (data as List).toList(growable: false),
    );
    return PageResult(
      (response.data ?? const [])
          .map(UserModel.fromJson)
          .toList(growable: false),
      PaginationMeta.fromJson(response.meta),
    );
  }

  Future<UserModel> user(int id) async {
    final response = await _api.get<Object?>(
      'pengguna/$id',
      decoder: (data) => data,
    );
    if (response.data == null) {
      throw StateError('Data pengguna tidak tersedia.');
    }
    return UserModel.fromJson(response.data);
  }

  Future<UserModel> createUser(Map<String, dynamic> data) =>
      _save('pengguna', data);

  Future<UserModel> updateUser(int id, Map<String, dynamic> data) =>
      _save('pengguna/$id', data, put: true);

  Future<PasswordResetResult> resetPassword(int id) async {
    final response = await _api.post<Object?>('pengguna/$id/reset-password');
    return PasswordResetResult.fromJson(response.data);
  }

  Future<UserModel> _save(
    String path,
    Map<String, dynamic> data, {
    bool put = false,
  }) async {
    final response = put
        ? await _api.put<Object?>(path, data: data, decoder: (value) => value)
        : await _api.post<Object?>(path, data: data, decoder: (value) => value);
    if (response.data == null) {
      throw StateError('Data pengguna tidak tersedia.');
    }
    return UserModel.fromJson(response.data);
  }
}
