import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_catalog/core/theme/app_theme.dart';
import 'package:product_catalog/data/models/product.dart';
import 'package:product_catalog/presentation/design_system/components/product_card.dart';

void main() {
  const product = Product(
    id: 1,
    title: 'Test Phone',
    description: 'A test product',
    price: 199.99,
    priceLabel: '\$199.99',
    discountPercentage: 15,
    rating: 4.7,
    stock: 25,
    brand: 'TestBrand',
    category: 'smartphones',
    thumbnail: 'https://cdn.dummyjson.com/product-images/1/thumbnail.webp',
    images: [],
  );

  Widget buildSubject({required bool isDark}) {
    return MaterialApp(
      theme: isDark ? AppTheme.dark : AppTheme.light,
      home: Scaffold(
        body: ProductCard(
          product: product,
          onTap: () {},
          selected: true,
        ),
      ),
    );
  }

  testWidgets('ProductCard displays title, brand, and rating', (tester) async {
    await tester.pumpWidget(buildSubject(isDark: false));

    expect(find.text('Test Phone'), findsOneWidget);
    expect(find.text('TestBrand'), findsOneWidget);
    expect(find.text('4.7'), findsOneWidget);
  });

  testWidgets('ProductCard renders in dark theme', (tester) async {
    await tester.pumpWidget(buildSubject(isDark: true));
    await tester.pump();

    expect(find.byType(ProductCard), findsOneWidget);
    expect(find.text('Test Phone'), findsOneWidget);
  });
}
