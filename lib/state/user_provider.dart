import 'package:flutter/foundation.dart';

import '../repositories/user_repository.dart';

class UserProvider extends ChangeNotifier {
  final UserRepository _repository;

  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _addresses = [];
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = false;

  UserProvider(this._repository);

  Map<String, dynamic>? get profile => _profile;
  List<Map<String, dynamic>> get addresses => List.unmodifiable(_addresses);
  List<Map<String, dynamic>> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;

  Future<void> loadProfile() async {
    _setLoading(true);
    try {
      _profile = await _repository.getProfile();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfile(Map<String, dynamic> payload) async {
    _setLoading(true);
    try {
      await _repository.updateProfile(payload);
      _profile = {...?_profile, ...payload};
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAddresses() async {
    _setLoading(true);
    try {
      _addresses = await _repository.getAddresses();
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> addAddress(Map<String, dynamic> address) async {
    _setLoading(true);
    try {
      await _repository.addAddress(address);
      _addresses = [..._addresses, address];
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> removeAddress(String id) async {
    _setLoading(true);
    try {
      await _repository.removeAddress(id);
      _addresses = _addresses.where((a) => a['id'] != id).toList();
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadOrders() async {
    _setLoading(true);
    try {
      _orders = await _repository.getOrders();
    } finally {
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

