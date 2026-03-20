class Product {
  final String id;
  final String name;
  final int price;
  final String description;
  final String category; 
  final Map<String, String> characteristics;
  final String modelUrl;
  final String sellerName;
  final double sellerRating;
  final int sellerOrders;
  final int reviewsCount;
  final String distance;
  final double scale;
  final bool hasArModel;
  final String? color;

  Product({
    required this.id, 
    required this.name, 
    required this.price, 
    required this.description, 
    required this.category, 
    required this.characteristics,
    required this.modelUrl, 
    required this.sellerName,
    required this.sellerRating,
    required this.sellerOrders,
    required this.reviewsCount,
    required this.distance,
    this.scale = 0.1,
    this.hasArModel = false,
    this.color,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? 'Без названия',
      price: json['price'] ?? 0,
      description: json['description'] ?? '',
      category: json['category'] ?? 'Мебель',
      characteristics: Map<String, String>.from(json['characteristics'] ?? {}),
      modelUrl: json['model_url'] ?? json['modelUrl'] ?? '', 
      sellerName: json['seller_name'] ?? json['sellerName'] ?? 'BuildAR Store',
      sellerRating: (json['seller_rating'] ?? json['sellerRating'] ?? 5.0).toDouble(),
      sellerOrders: json['seller_orders'] ?? json['sellerOrders'] ?? 0,
      reviewsCount: json['reviews_count'] ?? json['reviewsCount'] ?? 0,
      distance: json['distance'] ?? '',
      scale: (json['scale'] ?? 0.1).toDouble(),
      hasArModel: json['has_ar_model'] ?? json['hasArModel'] ?? true,
      color: json['color'],
    );
  }
}