import 'package:flutter/foundation.dart';
import '../repositories/auth_repository.dart';
import '../data/mock_data.dart';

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
      final mockUser = MockData.testAccounts.firstWhere(
        (acc) => acc['email'] == email && acc['password'] == password,
        orElse: () => {},
      );

      if (mockUser.isNotEmpty) {
        _state = AuthState(
          status: AuthStatus.authenticated, 
          user: {'name': mockUser['name'], 'email': email}
        );
        notifyListeners();
        return;
      }

      final user = await _repository.login(email: email, password: password);
      _state = AuthState(status: AuthStatus.authenticated, user: user);
    } catch (e) {
       // Ошибка бэка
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
    } catch (e) {
      debugPrint("Logout error: $e");
    } finally {
      _state = const AuthState(status: AuthStatus.unauthenticated, user: null);
      _setLoading(false);
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }
}