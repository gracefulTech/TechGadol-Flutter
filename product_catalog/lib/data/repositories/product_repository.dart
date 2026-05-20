import 'package:product_catalog/core/constants/app_constants.dart';
import 'package:product_catalog/data/datasources/product_remote_datasource.dart';
import 'package:product_catalog/data/models/product.dart';
import 'package:product_catalog/data/models/products_page.dart';

class ProductRepository {
  ProductRepository(this._remoteDataSource);

  final ProductRemoteDataSource _remoteDataSource;

  Future<ProductsPage> getProducts({
    required int skip,
    String? searchQuery,
    String? category,
  }) async {
    final hasSearch = searchQuery != null && searchQuery.isNotEmpty;
    final hasCategory = category != null && category.isNotEmpty && category != 'all';

    if (hasSearch && hasCategory) {
      return _searchWithinCategory(
        searchQuery: searchQuery,
        category: category,
        skip: skip,
      );
    }

    return _remoteDataSource.fetchProducts(
      limit: AppConstants.pageSize,
      skip: skip,
      searchQuery: hasSearch ? searchQuery : null,
      category: hasCategory ? category : null,
    );
  }

  Future<ProductsPage> _searchWithinCategory({
    required String searchQuery,
    required String category,
    required int skip,
  }) async {
    final page = await _remoteDataSource.fetchProducts(
      limit: AppConstants.pageSize,
      skip: skip,
      searchQuery: searchQuery,
    );
    final filtered = page.products
        .where((p) => p.category.toLowerCase() == category.toLowerCase())
        .toList();

    return ProductsPage(
      products: filtered,
      total: page.total,
      skip: skip,
      limit: AppConstants.pageSize,
    );
  }

  Future<List<String>> getCategories() {
    return _remoteDataSource.fetchCategories();
  }

  Future<Product> getProductById(int id) {
    return _remoteDataSource.fetchProductById(id);
  }
}
