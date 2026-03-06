import 'package:flutter/material.dart';
import '../data/cart_controller.dart';
import '../models/product.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(title: const Text("Корзина"), backgroundColor: Colors.white, elevation: 0),
      body: ValueListenableBuilder(
        valueListenable: CartController().items,
        builder: (context, List<Product> items, _) {
          if (items.isEmpty) return const Center(child: Text("Корзина пуста", style: TextStyle(fontSize: 18, color: Colors.grey)));
          
          int itemsTotal = items.fold(0, (sum, item) => sum + item.price);
          int deliveryFee = 500; // Фиксированная доставка для примера
          
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final product = items[i];
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Container(width: 60, height: 60, color: Colors.grey[200], child: const Icon(Icons.image)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text("${product.price} ₽", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => CartController().removeFromCart(product),
                          )
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              // БЛОК ОФОРМЛЕНИЯ ЗАКАЗА
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Товары:"), Text("$itemsTotal ₽")]),
                      const SizedBox(height: 5),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Доставка:"), Text("$deliveryFee ₽")]),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                        children: [const Text("Итого:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text("${itemsTotal + deliveryFee} ₽", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900))]
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          onPressed: () {
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Заказ успешно оформлен!")));
                             CartController().items.value = []; // Очищаем корзину
                          },
                          child: const Text("ОФОРМИТЬ ЗАКАЗ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      )
                    ],
                  ),
                ),
              )
            ],
          );
        }
      ),
    );
  }
}