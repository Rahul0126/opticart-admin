import 'package:cloud_firestore/cloud_firestore.dart';

/// Shared catalog shape for Opticart Admin and the opti_cart buyer app.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.sku,
    required this.description,
    required this.price,
    required this.originalPrice,
    required this.stock,
    required this.imageUrls,
    required this.sellerId,
    required this.active,
    required this.deliveryLabel,
    required this.returnDays,
    required this.isGenuine,
    this.rating = 0,
    this.reviewCount = 0,
  });

  final String id;
  final String name;
  final String brand;
  final String category;
  final String sku;
  final String description;
  final double price;
  final double originalPrice;
  final int stock;
  final List<String> imageUrls;
  final String sellerId;
  final bool active;
  final String deliveryLabel;
  final int returnDays;
  final bool isGenuine;
  final double rating;
  final int reviewCount;

  factory Product.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final imageUrls = data['imageUrls'] as List?;
    final legacyImageUrl = data['imageUrl'] as String?;
    final List<String> mappedImageUrls = imageUrls == null
        ? (legacyImageUrl == null || legacyImageUrl.isEmpty
              ? const <String>[]
              : [legacyImageUrl])
        : List<String>.from(imageUrls);
    final salePrice =
        data['sellingPrice'] as num? ??
        data['discountPrice'] as num? ??
        data['price'] as num? ??
        0;
    final mrp = data['originalPrice'] as num? ?? data['price'] as num? ?? salePrice;
    return Product(
      id: doc.id,
      name: data['name'] as String? ?? data['title'] as String? ?? '',
      brand: data['brand'] as String? ?? '',
      category: data['category'] as String? ?? '',
      sku: data['sku'] as String? ?? '',
      description: data['description'] as String? ?? '',
      price: salePrice.toDouble(),
      originalPrice: mrp.toDouble(),
      stock: (data['stock'] as num? ?? 0).toInt(),
      imageUrls: mappedImageUrls,
      sellerId: data['sellerId'] as String? ?? '',
      active: data['active'] as bool? ?? false,
      deliveryLabel: data['deliveryLabel'] as String? ?? 'Free Delivery',
      returnDays: (data['returnDays'] as num? ?? 7).toInt(),
      isGenuine: data['isGenuine'] as bool? ?? true,
      rating: (data['rating'] as num? ?? 0).toDouble(),
      reviewCount: (data['reviewCount'] as num? ?? 0).toInt(),
    );
  }
}
