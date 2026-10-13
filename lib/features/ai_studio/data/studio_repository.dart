import '../../../core/network/api_client.dart';
import '../domain/studio_models.dart';

class StudioRepository {
  StudioRepository(this._client);
  final ApiClient _client;

  Future<List<StudioProject>> projects() async {
    final response = await _client.dio.get<List<dynamic>>('/studio/projects/');
    return (response.data ?? const [])
        .map((value) => StudioProject.fromJson(value as Map<String, dynamic>))
        .toList();
  }

  Future<StudioProject> createProject(Map<String, dynamic> data) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/studio/projects/',
      data: data,
    );
    return StudioProject.fromJson(response.data!);
  }

  Future<StudioScript> script(String projectId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/studio/projects/$projectId/script/',
    );
    return StudioScript.fromJson(response.data!);
  }

  Future<StudioScript> saveScript(String projectId, String content) async {
    final response = await _client.dio.put<Map<String, dynamic>>(
      '/studio/projects/$projectId/script/',
      data: {'content': content},
    );
    return StudioScript.fromJson(response.data!);
  }

  Future<void> addCharacter(String projectId, Map<String, dynamic> data) =>
      _client.dio.post<void>(
        '/studio/projects/$projectId/characters/',
        data: data,
      );

  Future<void> addScene(String projectId, Map<String, dynamic> data) =>
      _client.dio.post<void>('/studio/projects/$projectId/scenes/', data: data);

  Future<Map<String, dynamic>> requestGeneration(
    String projectId,
    Map<String, dynamic> data,
  ) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/studio/projects/$projectId/generate/',
      data: data,
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> requestExport(String projectId) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/studio/projects/$projectId/exports/',
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> submit(
    String projectId,
    Map<String, dynamic> data,
  ) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/studio/projects/$projectId/publication/',
      data: data,
    );
    return response.data!;
  }
}
