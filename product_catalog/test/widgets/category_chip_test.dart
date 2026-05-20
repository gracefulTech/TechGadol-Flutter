import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_catalog/core/theme/app_theme.dart';
import 'package:product_catalog/presentation/design_system/components/category_chip.dart';

void main() {
  testWidgets('CategoryChip shows formatted label and handles tap', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: Scaffold(
          body: CategoryChip(
            label: 'smartphones',
            selected: true,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Smartphones'), findsOneWidget);

    await tester.tap(find.byType(FilterChip));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('CategoryChip renders All for all category', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CategoryChip(
            label: 'all',
            selected: false,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('All'), findsOneWidget);
  });
}
