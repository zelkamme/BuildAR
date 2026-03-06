import 'dart:convert';
import '../api/auth_api.dart';

class AuthRepository {
  final AuthApi _authApi; // Используем интерфейс, а не конкретный класс

  AuthRepository(this._authApi);

  Future<Map<String, dynamic>> login({required String email, required String password}) async {
    final response = await _authApi.login(email: email, password: password);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> signup({required String email, required String password, required String name}) async {
    final response = await _authApi.signup(email: email, password: password, name: name);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _authApi.getCurrentUser();
    return _handleResponse(response);
  }

  Future<void> logout() async {
    final response = await _authApi.logout();
    if (response.statusCode != 200) {
      throw Exception('Failed to logout');
    }
  }

  // Вспомогательный метод для обработки ответов
  Map<String, dynamic> _handleResponse(dynamic response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Request failed with status: ${response.statusCode}');
    }
  }
}


