import 'package:equatable/equatable.dart';
import 'package:product_catalog/data/models/product.dart';

enum ProductsStatus {
  initial,
  loading,
  loaded,
  loadingMore,
  error,
  empty,
}

class ProductsState extends Equatable {
  const ProductsState({
    this.status = ProductsStatus.initial,
    this.products = const [],
    this.total = 0,
    this.searchQuery = '',
    this.selectedCategory = 'all',
    this.errorMessage,
    this.hasMore = true,
  });

  final ProductsStatus status;
  final List<Product> products;
  final int total;
  final String searchQuery;
  final String selectedCategory;
  final String? errorMessage;
  final bool hasMore;

  bool get isInitialLoading =>
      status == ProductsStatus.loading && products.isEmpty;

  bool get isLoadingMore => status == ProductsStatus.loadingMore;

  ProductsState copyWith({
    ProductsStatus? status,
    List<Product>? products,
    int? total,
    String? searchQuery,
    String? selectedCategory,
    String? errorMessage,
    bool? hasMore,
    bool clearError = false,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      total: total ?? this.total,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  List<Object?> get props => [
        status,
        products,
        total,
        searchQuery,
        selectedCategory,
        errorMessage,
        hasMore,
      ];
}
