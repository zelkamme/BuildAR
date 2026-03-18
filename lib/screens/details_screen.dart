import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/cart_controller.dart';
import '../models/product.dart';
import '../state/wishlist_provider.dart';
import 'ar_view_screen.dart'; // ИМПОРТ AR ЭКРАНА

class DetailsScreen extends StatefulWidget {
  final Product product;
  const DetailsScreen({super.key, required this.product});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  int selectedTab = 0; 
  int selectedDelivery = 0; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions:[
          Consumer<WishlistProvider>(
            builder: (context, wishlist, _) {
              final isInWishlist = wishlist.items
                  .any((existing) => existing.id == widget.product.id);
              return IconButton(
                icon: Icon(
                  isInWishlist ? Icons.favorite : Icons.favorite_border,
                  color: isInWishlist ? Colors.red : Colors.grey,
                ),
                onPressed: () => wishlist.toggle(widget.product),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            Container(height: 250, width: double.infinity, color: Colors.grey[100], child: const Icon(Icons.inventory_2, size: 100, color: Colors.grey)),
            
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:[
                  Text("${widget.product.price} ₽", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                  Text(widget.product.name, style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 15),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50], 
                      borderRadius: BorderRadius.circular(12), 
                      border: Border.all(color: Colors.grey[200]!) 
                    ),
                    child: Row(
                      children:[
                        const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.store, color: Colors.white)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children:[
                              Text(widget.product.sellerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text("${widget.product.sellerOrders} заказов", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(children:[const Icon(Icons.star, color: Colors.orange, size: 16), Text(" ${widget.product.sellerRating}", style: const TextStyle(fontWeight: FontWeight.bold))]),
                            Text("${widget.product.reviewsCount} отзывов", style: const TextStyle(color: Colors.blue, fontSize: 12)),
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),

                  // КНОПКА ПРИМЕРКИ В AR ИЗ КАРТОЧКИ ТОВАРА
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[600],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                      ),
                      icon: const Icon(Icons.view_in_ar, color: Colors.white),
                      label: const Text("Посмотреть в комнате", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ARViewScreen()));
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text("Способ получения", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children:[
                      _deliveryChip(0, "Курьером", Icons.local_shipping),
                      const SizedBox(width: 10),
                      _deliveryChip(1, "Самовывоз", Icons.storefront),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children:[
                      _tabButton(0, "Описание"),
                      const SizedBox(width: 15),
                      _tabButton(1, "Характеристики"),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 10),

                  selectedTab == 0 
                    ? Text(widget.product.description, style: const TextStyle(fontSize: 15, height: 1.5))
                    : Column(
                        children: widget.product.characteristics.entries.map((e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children:[Text(e.key, style: const TextStyle(color: Colors.grey)), Text(e.value, style: const TextStyle(fontWeight: FontWeight.bold))],
                          ),
                        )).toList(),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(16),
        child: Row(
          children:[
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black,
                  side: const BorderSide(color: Colors.black),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Добавление в проект будет доступно в ближайшей версии.")),
                  );
                },
                child: const Text("ДОБАВИТЬ В ПРОЕКТ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  CartController().addToCart(widget.product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Добавлено в корзину")),
                  );
                },
                child: const Text("В КОРЗИНУ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _deliveryChip(int index, String text, IconData icon) {
    bool isSelected = selectedDelivery == index;
    return GestureDetector(
      onTap: () => setState(() => selectedDelivery = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? Colors.black : Colors.grey[300]!), 
        ),
        child: Row(
          children:[
            Icon(icon, size: 18, color: isSelected ? Colors.white : Colors.black),
            const SizedBox(width: 8),
            Text(text, style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(int index, String text) {
    bool isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => selectedTab = index),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Colors.black : Colors.grey,
          decoration: isSelected ? TextDecoration.underline : TextDecoration.none,
        ),
      ),
    );
  }
}