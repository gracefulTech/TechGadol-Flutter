import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:product_catalog/presentation/bloc/product_detail/product_detail_cubit.dart';
import 'package:product_catalog/presentation/design_system/components/empty_state.dart';
import 'package:product_catalog/presentation/design_system/components/error_state.dart';
import 'package:product_catalog/presentation/design_system/components/product_image.dart';
import 'package:product_catalog/presentation/design_system/components/product_skeleton.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.showBackButton = true,
  });

  final int productId;
  final bool showBackButton;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ProductDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId) {
      _load();
    }
  }

  void _load() {
    if (widget.productId > 0) {
      context.read<ProductDetailCubit>().loadProduct(widget.productId);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.productId <= 0) {
      return const Scaffold(
        body: EmptyState(
          title: 'Invalid product',
          message: 'The product ID is not valid.',
        ),
      );
    }

    return Scaffold(
      appBar: widget.showBackButton
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
              title: const Text('Product Details'),
            )
          : AppBar(title: const Text('Product Details')),
      body: BlocBuilder<ProductDetailCubit, ProductDetailState>(
        builder: (context, state) {
          switch (state.status) {
            case ProductDetailStatus.initial:
            case ProductDetailStatus.loading:
              return const Center(child: ProductListSkeleton(itemCount: 3));
            case ProductDetailStatus.error:
              return ErrorState(
                message: state.errorMessage ?? 'Failed to load product.',
                onRetry: _load,
              );
            case ProductDetailStatus.loaded:
              final product = state.product!;
              final gallery = product.images.isNotEmpty
                  ? product.images
                  : (product.hasValidThumbnail ? [product.thumbnail] : <String>[]);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (gallery.isNotEmpty)
                      SizedBox(
                        height: 220,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: gallery.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (_, index) => ProductImage(
                            imageUrl: gallery[index],
                            width: 280,
                            height: 220,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      )
                    else
                      ProductImage(
                        imageUrl: '',
                        height: 220,
                        width: double.infinity,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    const SizedBox(height: 20),
                    Text(
                      product.title,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.brand,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.7),
                          ),
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(
                      icon: Icons.sell_outlined,
                      label: 'Price',
                      value: product.hasDiscount
                          ? '${product.discountedPriceLabel} (${product.priceLabel})'
                          : product.priceLabel,
                    ),
                    _DetailRow(
                      icon: Icons.star_outline,
                      label: 'Rating',
                      value: '${product.rating.toStringAsFixed(1)} / 5',
                    ),
                    _DetailRow(
                      icon: Icons.inventory_2_outlined,
                      label: 'Stock',
                      value: product.stock > 0
                          ? '${product.stock} available'
                          : 'Out of stock',
                    ),
                    _DetailRow(
                      icon: Icons.category_outlined,
                      label: 'Category',
                      value: product.category,
                    ),
                    if (product.hasDiscount)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Chip(
                          label: Text(
                            '${product.discountPercentage.toStringAsFixed(0)}% OFF',
                          ),
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.12),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.description,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            height: 1.5,
                          ),
                    ),
                  ],
                ),
              );
          }
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
