import 'package:product_catalog/core/network/api_client.dart';
import 'package:product_catalog/data/models/product.dart';
import 'package:product_catalog/data/models/products_page.dart';

class ProductRemoteDataSource {
  ProductRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<ProductsPage> fetchProducts({
    required int limit,
    required int skip,
    String? searchQuery,
    String? category,
  }) async {
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final data = await _apiClient.getMap(
        '/products/search',
        queryParameters: {
          'q': searchQuery,
          'limit': limit,
          'skip': skip,
        },
      );
      return ProductsPage.fromJson(data);
    }

    if (category != null && category.isNotEmpty && category != 'all') {
      final data = await _apiClient.getMap('/products/category/$category');
      final page = ProductsPage.fromJson(data);
      final sliced = page.products.skip(skip).take(limit).toList();
      return ProductsPage(
        products: sliced,
        total: page.total,
        skip: skip,
        limit: limit,
      );
    }

    final data = await _apiClient.getMap(
      '/products',
      queryParameters: {'limit': limit, 'skip': skip},
    );
    return ProductsPage.fromJson(data);
  }

  Future<List<String>> fetchCategories() async {
    final data = await _apiClient.get('/products/categories');
    if (data is List) {
      return data.map((e) => e.toString()).toList();
    }
    if (data is Map && data['categories'] is List) {
      return (data['categories'] as List).map((e) => e.toString()).toList();
    }
    return [];
  }

  Future<Product> fetchProductById(int id) async {
    final data = await _apiClient.getMap('/products/$id');
    return Product.fromJson(data);
  }
}
