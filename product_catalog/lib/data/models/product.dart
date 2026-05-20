import 'package:equatable/equatable.dart';
import 'package:product_catalog/core/utils/product_validators.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.priceLabel,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.category,
    required this.thumbnail,
    required this.images,
  });

  final int id;
  final String title;
  final String description;
  final double? price;
  final String priceLabel;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String category;
  final String thumbnail;
  final List<String> images;

  bool get hasValidThumbnail => thumbnail.isNotEmpty;

  bool get hasDiscount => discountPercentage > 0 && price != null && price! > 0;

  double? get discountedPrice {
    if (!hasDiscount || price == null) return null;
    return price! * (1 - discountPercentage / 100);
  }

  String get discountedPriceLabel {
    final discounted = discountedPrice;
    if (discounted == null) return priceLabel;
    return '\$${discounted.toStringAsFixed(2)}';
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    double? price;
    if (rawPrice is num) {
      price = rawPrice.toDouble();
    }

    final rawDiscount = json['discountPercentage'];
    final discount = rawDiscount is num ? rawDiscount.toDouble() : 0.0;

    final rawImages = json['images'];
    final images = <String>[];
    if (rawImages is List) {
      for (final item in rawImages) {
        if (item is String) {
          final url = ProductValidators.sanitizeImageUrl(item);
          if (url.isNotEmpty) images.add(url);
        }
      }
    }

    var thumbnail = ProductValidators.sanitizeImageUrl(
      json['thumbnail'] as String?,
    );
    if (thumbnail.isEmpty && images.isNotEmpty) {
      thumbnail = images.first;
    }

    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: ProductValidators.sanitizeText(json['title'], fallback: 'Untitled'),
      description: ProductValidators.sanitizeText(
        json['description'],
        fallback: 'No description available.',
      ),
      price: price != null && price >= 0 ? price : null,
      priceLabel: ProductValidators.formatPrice(price),
      discountPercentage: discount.clamp(0, 100),
      rating: ProductValidators.sanitizeRating(json['rating']),
      stock: ProductValidators.sanitizeStock(json['stock']),
      brand: ProductValidators.sanitizeText(json['brand'], fallback: 'Unknown brand'),
      category: ProductValidators.sanitizeText(
        json['category'],
        fallback: 'Uncategorized',
      ),
      thumbnail: thumbnail,
      images: images,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        price,
        priceLabel,
        discountPercentage,
        rating,
        stock,
        brand,
        category,
        thumbnail,
        images,
      ];
}
