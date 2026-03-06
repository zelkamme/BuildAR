

import '../config/environment.dart';
import 'package:http/http.dart' as http;

abstract class AuthApi {
  Future<http.Response> login({required String email, required String password});
  Future<http.Response> signup({required String email, required String password, required String name});
  Future<http.Response> getCurrentUser();
  Future<http.Response> logout();
}

class HttpAuthApi implements AuthApi {
  final http.Client _client;
  final EnvironmentConfig _env;

  HttpAuthApi({
    http.Client? client,
    EnvironmentConfig? environment,
  })  : _client = client ?? http.Client(),
        _env = environment ?? AppEnvironments.current;

  Uri _uri(String path) => Uri.parse('${_env.apiBaseUrl}$path');

  @override
  Future<http.Response> login({
    required String email,
    required String password,
  }) {
    return _client.post(
      _uri('/auth/login'),
      body: {
        'email': email,
        'password': password,
      },
    );
  }

  @override
  Future<http.Response> signup({
    required String email,
    required String password,
    required String name,
  }) {
    return _client.post(
      _uri('/auth/signup'),
      body: {
        'email': email,
        'password': password,
        'name': name,
      },
    );
  }

  @override
  Future<http.Response> getCurrentUser() {
    return _client.get(_uri('/auth/me'));
  }

  @override
  Future<http.Response> logout() {
    return _client.post(_uri('/auth/logout'));
  }
}
