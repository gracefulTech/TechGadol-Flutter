import 'package:flutter_test/flutter_test.dart';
import 'package:product_catalog/core/utils/product_validators.dart';

void main() {
  group('ProductValidators', () {
    test('sanitizeImageUrl returns empty for null and invalid URLs', () {
      expect(ProductValidators.sanitizeImageUrl(null), '');
      expect(ProductValidators.sanitizeImageUrl(''), '');
      expect(ProductValidators.sanitizeImageUrl('not-a-url'), '');
    });

    test('sanitizeImageUrl returns valid https URL', () {
      expect(
        ProductValidators.sanitizeImageUrl('https://example.com/img.png'),
        'https://example.com/img.png',
      );
    });

    test('formatPrice returns unavailable for null and negative', () {
      expect(ProductValidators.formatPrice(null), 'Price unavailable');
      expect(ProductValidators.formatPrice(-5), 'Price unavailable');
    });

    test('formatPrice formats valid price', () {
      expect(ProductValidators.formatPrice(19.99), '\$19.99');
    });

    test('sanitizeText uses fallback for empty values', () {
      expect(
        ProductValidators.sanitizeText(null, fallback: 'Unknown'),
        'Unknown',
      );
      expect(
        ProductValidators.sanitizeText('  Acme  ', fallback: 'Unknown'),
        'Acme',
      );
    });

    test('sanitizeRating and sanitizeStock handle invalid values', () {
      expect(ProductValidators.sanitizeRating(null), 0);
      expect(ProductValidators.sanitizeRating(4.5), 4.5);
      expect(ProductValidators.sanitizeStock(-1), 0);
      expect(ProductValidators.sanitizeStock(10), 10);
    });
  });
}
