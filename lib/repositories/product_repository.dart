import '../api/catalog_api.dart';
import '../models/product.dart';

class ProductRepository {
  final CatalogApi _api;

  ProductRepository(this._api);

  Future<List<Product>> getProducts() {
    return _api.getProducts();
  }
}

