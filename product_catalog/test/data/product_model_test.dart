import 'package:flutter_test/flutter_test.dart';
import 'package:product_catalog/data/models/product.dart';
import 'package:product_catalog/data/models/products_page.dart';

void main() {
  group('Product', () {
    test('fromJson parses valid product', () {
      final product = Product.fromJson({
        'id': 1,
        'title': 'iPhone 9',
        'description': 'An apple mobile',
        'price': 499,
        'discountPercentage': 10.5,
        'rating': 4.5,
        'stock': 34,
        'brand': 'Apple',
        'category': 'smartphones',
        'thumbnail': 'https://cdn.dummyjson.com/thumb.jpg',
        'images': ['https://cdn.dummyjson.com/1.jpg'],
      });

      expect(product.id, 1);
      expect(product.title, 'iPhone 9');
      expect(product.price, 499);
      expect(product.priceLabel, '\$499.00');
      expect(product.brand, 'Apple');
      expect(product.hasDiscount, isTrue);
      expect(product.thumbnail, isNotEmpty);
    });

    test('fromJson handles missing fields with defaults', () {
      final product = Product.fromJson({
        'id': 2,
        'price': -10,
        'thumbnail': 'bad-url',
      });

      expect(product.title, 'Untitled');
      expect(product.brand, 'Unknown brand');
      expect(product.priceLabel, 'Price unavailable');
      expect(product.thumbnail, isEmpty);
    });
  });

  group('ProductsPage', () {
    test('fromJson and hasMore', () {
      final page = ProductsPage.fromJson({
        'products': [
          {'id': 1, 'title': 'A'},
          {'id': 2, 'title': 'B'},
        ],
        'total': 100,
        'skip': 0,
        'limit': 20,
      });

      expect(page.products, hasLength(2));
      expect(page.hasMore, isTrue);
    });
  });
}
