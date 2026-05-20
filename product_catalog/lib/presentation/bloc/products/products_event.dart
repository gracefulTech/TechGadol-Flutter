import 'package:equatable/equatable.dart';

abstract class ProductsEvent extends Equatable {
  const ProductsEvent();

  @override
  List<Object?> get props => [];
}

class ProductsStarted extends ProductsEvent {
  const ProductsStarted();
}

class ProductsSearchChanged extends ProductsEvent {
  const ProductsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class ProductsCategoryChanged extends ProductsEvent {
  const ProductsCategoryChanged(this.category);

  final String category;

  @override
  List<Object?> get props => [category];
}

class ProductsLoadMoreRequested extends ProductsEvent {
  const ProductsLoadMoreRequested();
}

class ProductsRetryRequested extends ProductsEvent {
  const ProductsRetryRequested();
}
