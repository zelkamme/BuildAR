abstract class UserApi {
  Future<Map<String, dynamic>> getProfile();
  Future<void> updateProfile(Map<String, dynamic> payload);

  /// Мои адреса
  Future<List<Map<String, dynamic>>> getAddresses();
  Future<void> addAddress(Map<String, dynamic> address);
  Future<void> removeAddress(String id);

  /// История заказов (read-only для клиента)
  Future<List<Map<String, dynamic>>> getOrders();
}

