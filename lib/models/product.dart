// lib/models/product.dart
import '../utils/constants.dart';

class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final double rating;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.rating,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // support numbers as strings
    final id = int.tryParse(json['id']?.toString() ?? '') ?? 0;
    final price = double.tryParse(json['price']?.toString() ?? '') ?? 0.0;
    final rating = double.tryParse(json['rating']?.toString() ?? '') ?? 0.0;

    // raw image value from API (could be full URL, protocol-relative, or relative path)
    final rawImage = (json['image_url'] ?? json['image'] ?? '').toString().trim();

    // normalize image URL for emulator:
    String imageUrl = rawImage;

    // 1) replace localhost with emulator host
    if (imageUrl.contains('localhost')) {
      imageUrl = imageUrl.replaceAll('localhost', '10.0.2.2');
    }

    // 2) if protocol-relative URL ("//..."), add http:
    if (imageUrl.startsWith('//')) {
      imageUrl = 'http:$imageUrl';
    }

    // 3) if it's a relative path (doesn't start with http), prepend base host
    //    kApiHost is like "http://10.0.2.2:85/iphone_api_store/api"
    if (imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
      var base = kApiHost;
      // remove trailing '/api' if present, so base becomes .../iphone_api_store
      if (base.endsWith('/api')) {
        base = base.substring(0, base.length - 4);
      }
      // ensure base has no trailing slash, then join with image path
      if (base.endsWith('/')) base = base.substring(0, base.length - 1);
      if (!imageUrl.startsWith('/')) imageUrl = '/$imageUrl';
      imageUrl = base + imageUrl;
    }

    return Product(
      id: id,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: price,
      imageUrl: imageUrl,
      rating: rating,
    );
  }
}
