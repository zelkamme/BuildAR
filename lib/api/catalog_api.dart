import '../models/product.dart';

abstract class CatalogApi {
  Future<List<Product>> getProducts();
}

