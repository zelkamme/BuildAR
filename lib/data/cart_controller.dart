import 'package:flutter/material.dart';
import '../models/product.dart';

class CartController {
  static final CartController _instance = CartController._internal();
  factory CartController() => _instance;
  CartController._internal();

  final ValueNotifier<List<Product>> items = ValueNotifier([]);

  void addToCart(Product product) {
    items.value = [...items.value, product];
  }

  void removeFromCart(Product product) {
    items.value = items.value.where((i) => i.id != product.id).toList();
  }
}