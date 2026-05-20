import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_catalog/data/models/product.dart';
import 'package:product_catalog/data/repositories/product_repository.dart';

enum ProductDetailStatus { initial, loading, loaded, error }

class ProductDetailState extends Equatable {
  const ProductDetailState({
    this.status = ProductDetailStatus.initial,
    this.product,
    this.errorMessage,
  });

  final ProductDetailStatus status;
  final Product? product;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, product, errorMessage];
}

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit(this._repository) : super(const ProductDetailState());

  final ProductRepository _repository;

  Future<void> loadProduct(int id) async {
    emit(const ProductDetailState(status: ProductDetailStatus.loading));
    try {
      final product = await _repository.getProductById(id);
      emit(
        ProductDetailState(
          status: ProductDetailStatus.loaded,
          product: product,
        ),
      );
    } catch (e) {
      emit(
        ProductDetailState(
          status: ProductDetailStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
