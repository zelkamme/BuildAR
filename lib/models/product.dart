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
}