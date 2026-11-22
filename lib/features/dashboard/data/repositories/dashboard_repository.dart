import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/features/dashboard/data/models/dashboard_models.dart';

class DashboardRepository {
  const DashboardRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<DashboardData> fetch({
    String period = 'today',
    String? start,
    String? end,
  }) async {
    final response = await _apiClient.get<DashboardData>(
      'dashboard',
      queryParameters: {
        'period': period,
        ...?start == null ? null : {'start': start},
        ...?end == null ? null : {'end': end},
      },
      decoder: (data) =>
          DashboardData.fromJson((data as Map).cast<String, dynamic>()),
    );
    if (response.data == null) {
      throw StateError('Dashboard response tidak memiliki data.');
    }
    return response.data!;
  }
}
