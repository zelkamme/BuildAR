import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/cart_controller.dart';
import '../models/product.dart';
import '../state/wishlist_provider.dart';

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
        actions: [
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
          children: [
            Container(
              height: 300, 
              width: double.infinity, 
              color: Colors.grey[100], 
              child: const Icon(Icons.inventory_2, size: 120, color: Colors.grey)
            ),
            
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${widget.product.price} ₽", 
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.product.name, 
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.grey[50], 
                      borderRadius: BorderRadius.circular(15), 
                      border: Border.all(color: Colors.grey[200]!) 
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Colors.blue, 
                          radius: 25,
                          child: Icon(Icons.store, color: Colors.white)
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.product.sellerName, 
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                              ),
                              Text(
                                "${widget.product.sellerOrders} заказов", 
                                style: const TextStyle(color: Colors.grey, fontSize: 13)
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(children: [
                              const Icon(Icons.star, color: Colors.orange, size: 18), 
                              Text(" ${widget.product.sellerRating}", style: const TextStyle(fontWeight: FontWeight.bold))
                            ]),
                            Text(
                              "${widget.product.reviewsCount} отзывов", 
                              style: const TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.w600)
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  const Text("Способ получения", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _deliveryChip(0, "Курьером", Icons.local_shipping),
                      const SizedBox(width: 10),
                      _deliveryChip(1, "Самовывоз", Icons.storefront),
                    ],
                  ),
                  const SizedBox(height: 30),

                  Row(
                    children: [
                      _tabButton(0, "Описание"),
                      const SizedBox(width: 20),
                      _tabButton(1, "Характеристики"),
                    ],
                  ),
                  const Divider(height: 30),

                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: selectedTab == 0 
                      ? Text(
                          widget.product.description, 
                          key: const ValueKey(0),
                          style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87)
                        )
                      : Column(
                          key: const ValueKey(1),
                          children: widget.product.characteristics.entries.map((e) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(e.key, style: const TextStyle(color: Colors.grey, fontSize: 15)),
                                Text(e.value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))
                              ],
                            ),
                          )).toList(),
                        ),
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))
          ]
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () {
                CartController().addToCart(widget.product);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("${widget.product.name} добавлен в корзину"),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text(
                "В КОРЗИНУ", 
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.1)
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _deliveryChip(int index, String text, IconData icon) {
    bool isSelected = selectedDelivery == index;
    return GestureDetector(
      onTap: () => setState(() => selectedDelivery = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? Colors.black : Colors.grey[300]!), 
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isSelected ? Colors.white : Colors.black),
            const SizedBox(width: 8),
            Text(
              text, 
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black, 
                fontWeight: FontWeight.bold,
                fontSize: 14
              )
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(int index, String text) {
    bool isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => selectedTab = index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 17,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
              color: isSelected ? Colors.black : Colors.grey,
            ),
          ),
          
          if (isSelected)
            Container(
              margin: const EdgeInsets.only(top: 4), 
              height: 2,
              width: 20,
              color: Colors.blue,
            )
        ],
      ),
    );
  }
}