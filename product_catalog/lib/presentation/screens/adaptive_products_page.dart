import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:product_catalog/core/constants/app_constants.dart';
import 'package:product_catalog/presentation/design_system/components/empty_state.dart';
import 'package:product_catalog/presentation/router/app_router.dart';
import 'package:product_catalog/presentation/screens/product_detail_screen.dart';
import 'package:product_catalog/presentation/screens/products_list_screen.dart';

class AdaptiveProductsPage extends StatelessWidget {
  const AdaptiveProductsPage({
    super.key,
    this.selectedProductId,
    this.showDetailOnly = false,
  });

  final String? selectedProductId;
  final bool showDetailOnly;

  @override
  Widget build(BuildContext context) {
    final isTablet = isTabletLayout(context);

    if (showDetailOnly && !isTablet) {
      return ProductDetailScreen(
        productId: int.tryParse(selectedProductId ?? '') ?? 0,
      );
    }

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: AppConstants.masterPanelWidth,
              child: ProductsListScreen(
                selectedProductId: selectedProductId,
                onProductTap: (id) => context.go('/products/$id'),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: selectedProductId != null
                  ? ProductDetailScreen(
                      productId: int.tryParse(selectedProductId!) ?? 0,
                      showBackButton: false,
                    )
                  : const EmptyState(
                      title: 'Select a product',
                      message:
                          'Choose a product from the list to view its details.',
                      icon: Icons.touch_app_outlined,
                    ),
            ),
          ],
        ),
      );
    }

    return ProductsListScreen(
      selectedProductId: selectedProductId,
      onProductTap: (id) => context.push('/products/$id'),
    );
  }
}
