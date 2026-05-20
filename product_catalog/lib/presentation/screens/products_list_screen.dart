import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_catalog/core/constants/app_constants.dart';
import 'package:product_catalog/presentation/bloc/categories/categories_cubit.dart';
import 'package:product_catalog/presentation/bloc/products/products_bloc.dart';
import 'package:product_catalog/presentation/bloc/products/products_event.dart';
import 'package:product_catalog/presentation/bloc/products/products_state.dart';
import 'package:product_catalog/presentation/bloc/theme/theme_cubit.dart';
import 'package:product_catalog/presentation/design_system/components/app_search_bar.dart';
import 'package:product_catalog/presentation/design_system/components/category_chip.dart';
import 'package:product_catalog/presentation/design_system/components/empty_state.dart';
import 'package:product_catalog/presentation/design_system/components/error_state.dart';
import 'package:product_catalog/presentation/design_system/components/product_card.dart';
import 'package:product_catalog/presentation/design_system/components/product_skeleton.dart';

class ProductsListScreen extends StatefulWidget {
  const ProductsListScreen({
    super.key,
    this.selectedProductId,
    this.onProductTap,
  });

  final String? selectedProductId;
  final void Function(int id)? onProductTap;

  @override
  State<ProductsListScreen> createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends State<ProductsListScreen>
    with AutomaticKeepAliveClientMixin {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    context.read<ProductsBloc>().add(const ProductsStarted());
    context.read<CategoriesCubit>().loadCategories();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= maxScroll - 200) {
      context.read<ProductsBloc>().add(const ProductsLoadMoreRequested());
    }
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(
      const Duration(milliseconds: AppConstants.searchDebounceMs),
      () {
        context.read<ProductsBloc>().add(ProductsSearchChanged(value.trim()));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            tooltip: 'Toggle theme',
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: AppSearchBar(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onClear: () {
                context
                    .read<ProductsBloc>()
                    .add(const ProductsSearchChanged(''));
              },
            ),
          ),
          _CategoryRow(
            onCategorySelected: (category) {
              context
                  .read<ProductsBloc>()
                  .add(ProductsCategoryChanged(category));
            },
          ),
          const SizedBox(height: 4),
          Expanded(child: _buildProductList()),
        ],
      ),
    );
  }

  Widget _buildProductList() {
    return BlocBuilder<ProductsBloc, ProductsState>(
      builder: (context, state) {
        if (state.status == ProductsStatus.error && state.products.isEmpty) {
          return ErrorState(
            message: state.errorMessage ?? 'Failed to load products.',
            onRetry: () {
              context.read<ProductsBloc>().add(const ProductsRetryRequested());
            },
          );
        }

        if (state.isInitialLoading) {
          return const ProductListSkeleton();
        }

        if (state.status == ProductsStatus.empty) {
          return const EmptyState();
        }

        return ListView.builder(
          controller: _scrollController,
          key: const PageStorageKey<String>('products_list'),
          itemCount: state.products.length + (state.isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= state.products.length) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final product = state.products[index];
            final isSelected =
                widget.selectedProductId == product.id.toString();

            return ProductCard(
              product: product,
              selected: isSelected,
              onTap: () => widget.onProductTap?.call(product.id),
            );
          },
        );
      },
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.onCategorySelected});

  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, catState) {
        return BlocBuilder<ProductsBloc, ProductsState>(
          builder: (context, productsState) {
            final categories = ['all', ...catState.categories];
            return SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 0),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return CategoryChip(
                    label: category,
                    selected: productsState.selectedCategory == category,
                    onTap: () => onCategorySelected(category),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
