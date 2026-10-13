import '../../../core/network/api_client.dart';

class AdminRepository {
  AdminRepository(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> overview({int days = 30}) async =>
      (await _client.dio.get<Map<String, dynamic>>(
        '/admin/overview/',
        queryParameters: {'days': days},
      )).data!;

  Future<List<Map<String, dynamic>>> moderation() async {
    final response = await _client.dio.get<dynamic>('/admin/moderation/');
    final data = response.data;
    return (data is Map
            ? data['results'] as List<dynamic>? ?? []
            : data as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> auditLogs() async {
    final response = await _client.dio.get<dynamic>('/admin/audit-logs/');
    final data = response.data;
    return (data is Map
            ? data['results'] as List<dynamic>? ?? []
            : data as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> health() async =>
      (await _client.dio.get<Map<String, dynamic>>(
        '/admin/system/health/',
      )).data!;
}
