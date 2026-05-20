import 'package:equatable/equatable.dart';
import 'package:product_catalog/data/models/product.dart';

class ProductsPage extends Equatable {
  const ProductsPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  bool get hasMore => skip + products.length < total;

  factory ProductsPage.fromJson(Map<String, dynamic> json) {
    final rawProducts = json['products'];
    final products = <Product>[];
    if (rawProducts is List) {
      for (final item in rawProducts) {
        if (item is Map<String, dynamic>) {
          products.add(Product.fromJson(item));
        }
      }
    }

    return ProductsPage(
      products: products,
      total: (json['total'] as num?)?.toInt() ?? products.length,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? products.length,
    );
  }

  @override
  List<Object?> get props => [products, total, skip, limit];
}
