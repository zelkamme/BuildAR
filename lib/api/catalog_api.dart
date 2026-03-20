import '../models/product.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/mock_data.dart';

abstract class CatalogApi {
  Future<List<Product>> getProducts();
}


class HttpCatalogApi implements CatalogApi {
  final String _url = 'http://130.49.148.135/api/v1/products';

  @override
  Future<List<Product>> getProducts() async {
    try {

      final response = await http.get(Uri.parse(_url))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isEmpty) return MockData.products;
        
        return data.map((item) => Product.fromJson(item)).toList();
      } else {
        print("Сервер ответил с ошибкой: ${response.statusCode}");
        return MockData.products;
      }
    } catch (e) {
      print("Ошибка сети или сервера: $e. Используем моки.");
      return MockData.products;
    }
  }
}