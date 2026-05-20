import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_catalog/core/network/api_client.dart';
import 'package:product_catalog/core/theme/app_theme.dart';
import 'package:product_catalog/data/datasources/product_remote_datasource.dart';
import 'package:product_catalog/data/repositories/product_repository.dart';
import 'package:product_catalog/presentation/bloc/categories/categories_cubit.dart';
import 'package:product_catalog/presentation/bloc/product_detail/product_detail_cubit.dart';
import 'package:product_catalog/presentation/bloc/products/products_bloc.dart';
import 'package:product_catalog/presentation/bloc/theme/theme_cubit.dart';
import 'package:product_catalog/presentation/router/app_router.dart';

class ProductCatalogApp extends StatelessWidget {
  ProductCatalogApp({super.key});

  final _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient();
    final dataSource = ProductRemoteDataSource(apiClient);
    final repository = ProductRepository(dataSource);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProductRepository>.value(value: repository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => ProductsBloc(repository)),
          BlocProvider(create: (_) => CategoriesCubit(repository)),
          BlocProvider(create: (_) => ProductDetailCubit(repository)),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp.router(
              title: 'Product Catalog',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
