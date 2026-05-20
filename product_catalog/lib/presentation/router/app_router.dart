import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:product_catalog/core/constants/app_constants.dart';
import 'package:product_catalog/presentation/screens/adaptive_products_page.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/products',
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, __) => '/products',
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) => AdaptiveProductsPage(
          selectedProductId: null,
        ),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = state.pathParameters['id'];
              final width = MediaQuery.sizeOf(context).width;
              if (width >= AppConstants.tabletBreakpoint) {
                return AdaptiveProductsPage(
                  selectedProductId: id,
                );
              }
              return AdaptiveProductsPage(
                selectedProductId: id,
                showDetailOnly: true,
              );
            },
          ),
        ],
      ),
    ],
  );
}

bool isTabletLayout(BuildContext context) {
  return MediaQuery.sizeOf(context).width >= AppConstants.tabletBreakpoint;
}
