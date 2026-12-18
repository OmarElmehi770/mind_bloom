import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_badges.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_choice_chip.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../domain/entities/product.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import '../cubit/marketplace_cubit.dart';
import '../cubit/marketplace_state.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Sensory Toys',
    'Speech & Language',
    'Fine Motor',
    'Parenting Books',
    'Feeding & Sleep',
  ];

  final List<String> _ageBands = [
    'All',
    '0–2 yrs',
    '1–3 yrs',
    '2–5 yrs',
    '3–6 yrs',
  ];

  @override
  void initState() {
    super.initState();
    context.read<MarketplaceCubit>().loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _iconForProduct(String iconName) {
    switch (iconName) {
      case 'toys':
        return Icons.toys_outlined;
      case 'record_voice_over':
        return Icons.record_voice_over_outlined;
      case 'spa':
        return Icons.spa_outlined;
      case 'extension':
        return Icons.extension_outlined;
      case 'menu_book':
        return Icons.menu_book_outlined;
      case 'restaurant':
        return Icons.restaurant_outlined;
      case 'bedtime':
        return Icons.bedtime_outlined;
      default:
        return Icons.shopping_bag_outlined;
    }
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Sensory Toys':
        return AppColors.secondary;
      case 'Speech & Language':
        return AppColors.primary;
      case 'Fine Motor':
        return AppColors.primaryDark;
      case 'Parenting Books':
        return AppColors.secondaryDark;
      case 'Feeding & Sleep':
        return AppColors.calAppointment;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Partner Marketplace'),
        actions: [
          IconButton(
            tooltip: 'My Orders',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push(AppRoutes.myOrders),
          ),
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    tooltip: 'Shopping Cart',
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () => context.push(AppRoutes.cart),
                  ),
                  if (state.itemCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          '${state.itemCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: BlocBuilder<MarketplaceCubit, MarketplaceState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => context.read<MarketplaceCubit>().loadProducts(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                // Search Input
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search products, brands, or sensory tools...',
                    hintStyle: AppTypography.caption,
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              context.read<MarketplaceCubit>().search('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.input),
                      borderSide: const BorderSide(color: AppColors.outline),
                    ),
                  ),
                  onChanged: (val) => context.read<MarketplaceCubit>().search(val),
                ),
                const SizedBox(height: AppSpacing.md),

                // Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final isSelected = state.selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: MbChoiceChip(
                          label: cat,
                          selected: isSelected,
                          onSelected: (_) =>
                              context.read<MarketplaceCubit>().selectCategory(cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),

                // Age Band Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text('Age:', style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold)),
                      ),
                      ..._ageBands.map((band) {
                        final isSelected = state.selectedAgeBand == band;
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: MbChoiceChip(
                            label: band,
                            selected: isSelected,
                            onSelected: (_) =>
                                context.read<MarketplaceCubit>().selectAgeBand(band),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Header & Results Count
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Curated Healthcare Tools (${state.products.length})',
                      style: AppTypography.h3,
                    ),
                    const MbBadge(
                      label: 'Verified Partner Goods',
                      foreground: AppColors.success,
                      background: AppColors.successContainer,
                      icon: Icons.verified_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Product Feed / Loading / Empty
                if (state.status == MarketplaceStatus.loading && state.products.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.products.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No Products Found',
                      message: 'Try adjusting your search query or category filters.',
                      actionLabel: 'Reset Filters',
                      onAction: () {
                        _searchController.clear();
                        context.read<MarketplaceCubit>().clearFilters();
                      },
                    ),
                  )
                else
                  ...state.products.map((p) => _ProductCard(
                        product: p,
                        icon: _iconForProduct(p.iconName),
                        brandColor: _categoryColor(p.category),
                        onTap: () => context.push('/marketplace/product/${p.id}'),
                        onAddToCart: () {
                          context.read<CartCubit>().addItem(p);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Added "${p.name}" to cart'),
                              action: SnackBarAction(
                                label: 'View Cart',
                                onPressed: () => context.push(AppRoutes.cart),
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      )),
                const SizedBox(height: 60),
              ],
            ),
          );
        },
      ),
      floatingActionButton: BlocBuilder<CartCubit, CartState>(
        builder: (context, cartState) {
          if (cartState.itemCount == 0) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            backgroundColor: AppColors.secondary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text('Cart (${cartState.itemCount} • ${cartState.subtotalEgp} EGP)'),
            onPressed: () => context.push(AppRoutes.cart),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.icon,
    required this.brandColor,
    required this.onTap,
    required this.onAddToCart,
  });

  final Product product;
  final IconData icon;
  final Color brandColor;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: MbCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Programmatic Product Visual Block
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: brandColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(color: brandColor.withValues(alpha: 0.25)),
                  ),
                  child: Center(
                    child: Icon(icon, color: brandColor, size: 36),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              product.partnerName,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const MbBadge(
                            label: 'Approved',
                            foreground: AppColors.success,
                            background: AppColors.successContainer,
                            icon: Icons.verified_user_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.name,
                        style: AppTypography.label.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              product.ageBand,
                              style: AppTypography.caption.copyWith(fontSize: 11),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                          const SizedBox(width: 2),
                          Text(
                            '${product.rating} (${product.reviewCount})',
                            style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${product.priceEgp} EGP',
                      style: AppTypography.h3.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      product.stock > 0
                          ? (product.isLowStock
                              ? 'Low Stock: ${product.stock} left'
                              : 'In Stock (${product.stock})')
                          : 'Out of Stock',
                      style: AppTypography.caption.copyWith(
                        color: product.stock > 0
                            ? (product.isLowStock ? AppColors.warning : AppColors.success)
                            : AppColors.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                product.stock > 0
                    ? ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                          ),
                        ),
                        icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                        label: const Text('Add to Cart', style: TextStyle(fontSize: 13)),
                        onPressed: onAddToCart,
                      )
                    : OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                          ),
                        ),
                        onPressed: null,
                        child: const Text('Sold Out', style: TextStyle(fontSize: 13)),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
