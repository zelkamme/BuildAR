// lib/state/auth_provider.dart
import 'package:flutter/foundation.dart';


import '../repositories/auth_repository.dart';

enum AuthStatus {
  unknown,
  authenticated,
  unauthenticated,
}

class AuthState {
  final AuthStatus status;
  final Map<String, dynamic>? user;

  const AuthState({
    required this.status,
    this.user,
  });

  const AuthState.unknown() : this(status: AuthStatus.unknown);

  AuthState copyWith({
    AuthStatus? status,
    Map<String, dynamic>? user,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
    );
  }
}

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthState _state = const AuthState.unknown();
  bool _isLoading = false;

  AuthProvider(this._repository);

  AuthState get state => _state;
  bool get isLoading => _isLoading;

  bool get isAuthenticated => _state.status == AuthStatus.authenticated;

  Future<void> loadCurrentUser() async {
    _setLoading(true);
    try {
      final user = await _repository.getCurrentUser();
      _state = AuthState(status: AuthStatus.authenticated, user: user);
    } catch (_) {
      _state = const AuthState(status: AuthStatus.unauthenticated);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> login({required String email, required String password}) async {
    _setLoading(true);
    try {
      final user = await _repository.login(email: email, password: password);
      _state = AuthState(status: AuthStatus.authenticated, user: user);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register({required String name, required String email, required String password}) async {
    _setLoading(true);
    try {
      final user = await _repository.signup(
        name: name,
        email: email,
        password: password,
      );
      _state = AuthState(status: AuthStatus.authenticated, user: user);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _repository.logout();
      _state = const AuthState(status: AuthStatus.unauthenticated);
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }
}