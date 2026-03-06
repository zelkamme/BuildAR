import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../models/product.dart';
import '../state/wishlist_provider.dart';
import 'details_screen.dart';
import 'wishlist_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final List<String> categories = ["Все", "Мебель", "Обувь", "Декор", "Техника"];
  int selectedCategory = 0;
  String searchQuery = "";

  int? minPrice;
  int? maxPrice;
  bool onlyAr = false;
  String sort = "По умолчанию";
  final List<String> sortOptions = const [
    "По умолчанию",
    "Цена: сначала дешевле",
    "Цена: сначала дороже",
    "По популярности",
  ];

  List<Product> get filteredProducts {
    final products = MockData.products.where((p) {
      final matchesCategory =
          selectedCategory == 0 || p.category == categories[selectedCategory];
      final matchesSearch =
          p.name.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesPriceMin = minPrice == null || p.price >= minPrice!;
      final matchesPriceMax = maxPrice == null || p.price <= maxPrice!;
      final matchesAr = !onlyAr || p.hasArModel;
      return matchesCategory &&
          matchesSearch &&
          matchesPriceMin &&
          matchesPriceMax &&
          matchesAr;
    }).toList();

    products.sort((a, b) {
      switch (sort) {
        case "Цена: сначала дешевле":
          return a.price.compareTo(b.price);
        case "Цена: сначала дороже":
          return b.price.compareTo(a.price);
        case "По популярности":
          return b.reviewsCount.compareTo(a.reviewsCount);
        default:
          return 0;
      }
    });

    return products;
  }

  @override
  Widget build(BuildContext context) {
    final displayedProducts = filteredProducts;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            onChanged: (value) => setState(() => searchQuery = value),
            decoration: const InputDecoration(
              hintText: "Поиск товаров...",
              prefixIcon: Icon(Icons.search, color: Colors.grey),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.redAccent),
            tooltip: "Избранное",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WishlistScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemBuilder: (context, i) {
                return GestureDetector(
                  onTap: () => setState(() => selectedCategory = i),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: selectedCategory == i ? Colors.black : Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      categories[i],
                      style: TextStyle(color: selectedCategory == i ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            color: Colors.white,
            padding:
                const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showFiltersSheet(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.filter_list, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Фильтры и сортировка',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[800],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (minPrice != null ||
                    maxPrice != null ||
                    onlyAr ||
                    sort != 'По умолчанию')
                  TextButton(
                    onPressed: () {
                      setState(() {
                        minPrice = null;
                        maxPrice = null;
                        onlyAr = false;
                        sort = 'По умолчанию';
                      });
                    },
                    child: const Text('Сбросить'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: displayedProducts.isEmpty 
              ? const Center(child: Text("Ничего не найдено", style: TextStyle(color: Colors.grey, fontSize: 16)))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: displayedProducts.length,
                  itemBuilder: (context, index) {
                    return _buildProductCard(context, displayedProducts[index]);
                  },
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    final wishlist = context.watch<WishlistProvider>();
    final isInWishlist =
        wishlist.items.any((existing) => existing.id == product.id);

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailsScreen(product: product),
          ),
        ),
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.image,
                  size: 40,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${product.price} ₽",
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 14,
                          color: Colors.orange,
                        ),
                        Text(
                          " ${product.sellerRating}",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          " • ${product.sellerName}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isInWishlist ? Icons.favorite : Icons.favorite_border,
                  color: isInWishlist ? Colors.red : Colors.grey,
                ),
                onPressed: () => wishlist.toggle(product),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFiltersSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Фильтры и сортировка', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Цена от',
                  prefixIcon: Icon(Icons.attach_money, size: 18),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() => minPrice = int.tryParse(value));
                },
              ),
              SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Цена до',
                  prefixIcon: Icon(Icons.attach_money, size: 18),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() => maxPrice = int.tryParse(value));
                },
              ),
              SizedBox(height: 16),
              CheckboxListTile(
                title: Text('Только товары с AR-моделью'),
                value: onlyAr,
                onChanged: (value) {
                  setState(() => onlyAr = value ?? false);
                },
              ),
              SizedBox(height: 24),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: 'Сортировка'),
                initialValue: sort,
                items: sortOptions.map((option) {
                  return DropdownMenuItem<String>(
                    value: option,
                    child: Text(option),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => sort = value ?? "По умолчанию");
                },
              ),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text('Применить'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
              ),
            ],
          ),
        );
      },
    );
  }
}