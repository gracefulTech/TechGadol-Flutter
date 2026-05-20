import 'package:product_catalog/core/utils/app_logger.dart';

abstract final class ProductValidators {
  static String sanitizeImageUrl(String? url) {
    if (url == null || url.trim().isEmpty) {
      AppLogger.warning('Missing or empty image URL');
      return '';
    }
    final trimmed = url.trim();
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      AppLogger.warning('Invalid image URL: $trimmed');
      return '';
    }
    return trimmed;
  }

  static String formatPrice(double? price) {
    if (price == null || price < 0) {
      AppLogger.error('Missing or negative price: $price');
      return 'Price unavailable';
    }
    return '\$${price.toStringAsFixed(2)}';
  }

  static String sanitizeText(String? value, {required String fallback}) {
    if (value == null || value.trim().isEmpty) {
      return fallback;
    }
    return value.trim();
  }

  static double sanitizeRating(dynamic value) {
    if (value is num && value >= 0) {
      return value.toDouble();
    }
    return 0;
  }

  static int sanitizeStock(dynamic value) {
    if (value is num && value >= 0) {
      return value.toInt();
    }
    return 0;
  }
}
