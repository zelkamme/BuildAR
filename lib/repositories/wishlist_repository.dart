import '../api/wishlist_api.dart';
import '../models/product.dart';

class WishlistRepository {
  final WishlistApi _api;

  WishlistRepository(this._api);

  Future<List<Product>> getWishlist() => _api.getWishlist();

  Future<void> addToWishlist(Product product) => _api.addToWishlist(product);

  Future<void> removeFromWishlist(String productId) =>
      _api.removeFromWishlist(productId);
}

