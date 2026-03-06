import 'package:flutter/foundation.dart';

import '../repositories/projects_repository.dart';

class ProjectsProvider extends ChangeNotifier {
  final ProjectsRepository _repository;

  List<Map<String, dynamic>> _projects = const [];
  Map<String, dynamic>? _currentProject;
  bool _isLoading = false;

  ProjectsProvider(this._repository);

  List<Map<String, dynamic>> get projects => _projects;
  Map<String, dynamic>? get currentProject => _currentProject;
  bool get isLoading => _isLoading;

  Future<void> loadProjects() async {
    _setLoading(true);
    try {
      _projects = await _repository.getProjects();
    } finally {
      _setLoading(false);
    }
  }

  void selectProject(Map<String, dynamic> project) {
    _currentProject = project;
    notifyListeners();
  }

  Future<void> createProject(Map<String, dynamic> payload) async {
    final created = await _repository.createProject(payload);
    _projects = [..._projects, created];
    _currentProject = created;
    notifyListeners();
  }

  Future<void> updateCurrentProject(Map<String, dynamic> payload) async {
    final current = _currentProject;
    if (current == null) return;

    final updated =
        await _repository.updateProject(current['id'] as String, payload);
    _projects = _projects
        .map((p) => p['id'] == updated['id'] ? updated : p)
        .toList();
    _currentProject = updated;
    notifyListeners();
  }

  Future<void> deleteProject(String id) async {
    await _repository.deleteProject(id);
    _projects = _projects.where((p) => p['id'] != id).toList();
    if (_currentProject?['id'] == id) {
      _currentProject = null;
    }
    notifyListeners();
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }
}

