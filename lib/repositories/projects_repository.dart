import '../api/projects_api.dart';

class ProjectsRepository {
  final ProjectsApi _api;

  ProjectsRepository(this._api);

  Future<List<Map<String, dynamic>>> getProjects() => _api.getProjects();

  Future<Map<String, dynamic>> createProject(Map<String, dynamic> payload) =>
      _api.createProject(payload);

  Future<Map<String, dynamic>> updateProject(
    String id,
    Map<String, dynamic> payload,
  ) =>
      _api.updateProject(id, payload);

  Future<void> deleteProject(String id) => _api.deleteProject(id);
}

