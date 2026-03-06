import '../models/product.dart';

abstract class WishlistApi {
  Future<List<Product>> getWishlist();
  Future<void> addToWishlist(Product product);
  Future<void> removeFromWishlist(String productId);
}

