import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_catalog/data/repositories/product_repository.dart';

enum CategoriesStatus { initial, loading, loaded, error }

class CategoriesState extends Equatable {
  const CategoriesState({
    this.status = CategoriesStatus.initial,
    this.categories = const [],
    this.errorMessage,
  });

  final CategoriesStatus status;
  final List<String> categories;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, categories, errorMessage];
}

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._repository) : super(const CategoriesState());

  final ProductRepository _repository;

  Future<void> loadCategories() async {
    if (state.status == CategoriesStatus.loaded) return;
    emit(const CategoriesState(status: CategoriesStatus.loading));
    try {
      final categories = await _repository.getCategories();
      emit(
        CategoriesState(
          status: CategoriesStatus.loaded,
          categories: categories,
        ),
      );
    } catch (e) {
      emit(
        CategoriesState(
          status: CategoriesStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
