import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../repositories/wishlist_repository.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistRepository _repository;

  List<Product> _items = const [];
  bool _isLoading = false;

  WishlistProvider(this._repository);

  List<Product> get items => _items;
  bool get isLoading => _isLoading;

  Future<void> loadWishlist() async {
    _setLoading(true);
    try {
      _items = await _repository.getWishlist();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggle(Product product) async {
    final isInWishlist =
        _items.any((existing) => existing.id == product.id);

    if (isInWishlist) {
      _items = _items.where((p) => p.id != product.id).toList();
      notifyListeners();
      await _repository.removeFromWishlist(product.id);
    } else {
      _items = [..._items, product];
      notifyListeners();
      await _repository.addToWishlist(product);
    }
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }
}

