import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_catalog/data/models/product.dart';
import 'package:product_catalog/data/models/products_page.dart';
import 'package:product_catalog/data/repositories/product_repository.dart';
import 'package:product_catalog/presentation/bloc/products/products_bloc.dart';
import 'package:product_catalog/presentation/bloc/products/products_event.dart';
import 'package:product_catalog/presentation/bloc/products/products_state.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository repository;
  late ProductsBloc bloc;

  const sampleProduct = Product(
    id: 1,
    title: 'Phone',
    description: 'Desc',
    price: 99,
    priceLabel: '\$99.00',
    discountPercentage: 0,
    rating: 4,
    stock: 10,
    brand: 'Brand',
    category: 'phones',
    thumbnail: 'https://example.com/a.jpg',
    images: [],
  );

  setUp(() {
    repository = MockProductRepository();
    bloc = ProductsBloc(repository);
  });

  tearDown(() => bloc.close());

  group('ProductsBloc', () {
    blocTest<ProductsBloc, ProductsState>(
      'emits loading then loaded on ProductsStarted',
      build: () {
        when(
          () => repository.getProducts(
            skip: any(named: 'skip'),
            searchQuery: any(named: 'searchQuery'),
            category: any(named: 'category'),
          ),
        ).thenAnswer(
          (_) async => const ProductsPage(
            products: [sampleProduct],
            total: 1,
            skip: 0,
            limit: 20,
          ),
        );
        return bloc;
      },
      act: (b) => b.add(const ProductsStarted()),
      expect: () => [
        isA<ProductsState>().having(
          (s) => s.status,
          'status',
          ProductsStatus.loading,
        ),
        isA<ProductsState>()
            .having((s) => s.status, 'status', ProductsStatus.loaded)
            .having((s) => s.products, 'products', [sampleProduct]),
      ],
    );

    blocTest<ProductsBloc, ProductsState>(
      'emits empty when no products returned',
      build: () {
        when(
          () => repository.getProducts(
            skip: any(named: 'skip'),
            searchQuery: any(named: 'searchQuery'),
            category: any(named: 'category'),
          ),
        ).thenAnswer(
          (_) async => const ProductsPage(
            products: [],
            total: 0,
            skip: 0,
            limit: 20,
          ),
        );
        return bloc;
      },
      act: (b) => b.add(const ProductsStarted()),
      expect: () => [
        isA<ProductsState>().having(
          (s) => s.status,
          'status',
          ProductsStatus.loading,
        ),
        isA<ProductsState>().having(
          (s) => s.status,
          'status',
          ProductsStatus.empty,
        ),
      ],
    );

    blocTest<ProductsBloc, ProductsState>(
      'emits error on failure',
      build: () {
        when(
          () => repository.getProducts(
            skip: any(named: 'skip'),
            searchQuery: any(named: 'searchQuery'),
            category: any(named: 'category'),
          ),
        ).thenThrow(Exception('Network error'));
        return bloc;
      },
      act: (b) => b.add(const ProductsStarted()),
      expect: () => [
        isA<ProductsState>().having(
          (s) => s.status,
          'status',
          ProductsStatus.loading,
        ),
        isA<ProductsState>().having(
          (s) => s.status,
          'status',
          ProductsStatus.error,
        ),
      ],
    );
  });
}
