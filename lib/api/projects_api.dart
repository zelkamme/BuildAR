import '../models/product.dart';

class ProjectItem {
  final Product product;

  const ProjectItem({
    required this.product,
  });
}

abstract class ProjectsApi {
  Future<List<Map<String, dynamic>>> getProjects();
  Future<Map<String, dynamic>> createProject(Map<String, dynamic> payload);
  Future<Map<String, dynamic>> updateProject(String id, Map<String, dynamic> payload);
  Future<void> deleteProject(String id);
}

