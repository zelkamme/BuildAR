import '../api/user_api.dart';

class UserRepository {
  final UserApi _api;

  UserRepository(this._api);

  Future<Map<String, dynamic>> getProfile() => _api.getProfile();

  Future<void> updateProfile(Map<String, dynamic> payload) =>
      _api.updateProfile(payload);

  Future<List<Map<String, dynamic>>> getAddresses() => _api.getAddresses();

  Future<void> addAddress(Map<String, dynamic> address) =>
      _api.addAddress(address);

  Future<void> removeAddress(String id) => _api.removeAddress(id);

  Future<List<Map<String, dynamic>>> getOrders() => _api.getOrders();
}

