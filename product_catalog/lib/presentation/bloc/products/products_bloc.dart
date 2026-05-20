import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_catalog/data/models/product.dart';
import 'package:product_catalog/data/repositories/product_repository.dart';
import 'package:product_catalog/presentation/bloc/products/products_event.dart';
import 'package:product_catalog/presentation/bloc/products/products_state.dart';

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc(this._repository) : super(const ProductsState()) {
    on<ProductsStarted>(_onStarted);
    on<ProductsSearchChanged>(_onSearchChanged);
    on<ProductsCategoryChanged>(_onCategoryChanged);
    on<ProductsLoadMoreRequested>(_onLoadMore);
    on<ProductsRetryRequested>(_onRetry);
  }

  final ProductRepository _repository;

  Future<void> _onStarted(
    ProductsStarted event,
    Emitter<ProductsState> emit,
  ) async {
    await _fetchProducts(emit, reset: true);
  }

  Future<void> _onSearchChanged(
    ProductsSearchChanged event,
    Emitter<ProductsState> emit,
  ) async {
    emit(state.copyWith(searchQuery: event.query, clearError: true));
    await _fetchProducts(emit, reset: true);
  }

  Future<void> _onCategoryChanged(
    ProductsCategoryChanged event,
    Emitter<ProductsState> emit,
  ) async {
    emit(state.copyWith(selectedCategory: event.category, clearError: true));
    await _fetchProducts(emit, reset: true);
  }

  Future<void> _onLoadMore(
    ProductsLoadMoreRequested event,
    Emitter<ProductsState> emit,
  ) async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status == ProductsStatus.loading) {
      return;
    }
    await _fetchProducts(emit, reset: false);
  }

  Future<void> _onRetry(
    ProductsRetryRequested event,
    Emitter<ProductsState> emit,
  ) async {
    await _fetchProducts(emit, reset: true);
  }

  Future<void> _fetchProducts(
    Emitter<ProductsState> emit, {
    required bool reset,
  }) async {
    if (reset) {
      emit(
        state.copyWith(
          status: ProductsStatus.loading,
          products: const [],
          clearError: true,
        ),
      );
    } else {
      emit(state.copyWith(status: ProductsStatus.loadingMore));
    }

    try {
      final skip = reset ? 0 : state.products.length;
      final page = await _repository.getProducts(
        skip: skip,
        searchQuery:
            state.searchQuery.isEmpty ? null : state.searchQuery,
        category: state.selectedCategory,
      );

      final merged = reset
          ? page.products
          : _mergeProducts(state.products, page.products);

      if (merged.isEmpty) {
        emit(
          state.copyWith(
            status: ProductsStatus.empty,
            products: merged,
            total: page.total,
            hasMore: false,
            clearError: true,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: ProductsStatus.loaded,
          products: merged,
          total: page.total,
          hasMore: page.hasMore && merged.length < page.total,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ProductsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  List<Product> _mergeProducts(
    List<Product> existing,
    List<Product> incoming,
  ) {
    final ids = existing.map((p) => p.id).toSet();
    return [
      ...existing,
      ...incoming.where((p) => !ids.contains(p.id)),
    ];
  }
}
