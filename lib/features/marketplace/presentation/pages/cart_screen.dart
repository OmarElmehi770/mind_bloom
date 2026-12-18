import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../domain/entities/product.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  IconData _iconForProduct(String iconName) {
    switch (iconName) {
      case 'toys':
        return Icons.toys_outlined;
      case 'record_voice_over':
        return Icons.record_voice_over_outlined;
      case 'draw':
        return Icons.draw_outlined;
      case 'menu_book':
        return Icons.menu_book_outlined;
      case 'bedtime':
        return Icons.bedtime_outlined;
      case 'hearing':
        return Icons.hearing_outlined;
      case 'psychology':
        return Icons.psychology_outlined;
      case 'extension':
        return Icons.extension_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              if (state.items.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => _confirmClearCart(context),
                child: const Text('Clear', style: TextStyle(color: AppColors.error)),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            return Center(
              child: MbEmptyState(
                icon: Icons.shopping_bag_outlined,
                title: 'Your cart is empty',
                message: 'Discover developmental toys and specialist-approved tools for your child.',
                actionLabel: 'Browse Marketplace',
                onAction: () => context.push(AppRoutes.marketplace),
              ),
            );
          }

          final validation = state.stockValidation;
          final hasStockError = validation != null && !validation.isValid;

          return Column(
            children: [
              if (hasStockError)
                Container(
                  color: AppColors.error.withValues(alpha: 0.1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Some items exceed available stock. Please adjust quantities to proceed.',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: state.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final item = state.items[index];
                    final stockLimit = validation?.outOfStockItems[item.product.id];
                    final isItemExceeded = stockLimit != null && item.quantity > stockLimit;

                    return _buildCartItemCard(context, item, isItemExceeded, stockLimit);
                  },
                ),
              ),

              // Summary and Checkout sticky bottom
              _buildCheckoutBottomBar(context, state),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCartItemCard(
    BuildContext context,
    CartItem item,
    bool isItemExceeded,
    int? stockLimit,
  ) {
    final cubit = context.read<CartCubit>();

    return MbCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Programmatic product thumbnail
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Icon(
                  _iconForProduct(item.product.iconName),
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
              const SizedBox(width: AppSpacing.md),

              // Title and Price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      item.product.partnerName,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${item.product.priceEgp} EGP each',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Delete action
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary, size: 20),
                onPressed: () => cubit.removeItem(item.product.id),
                tooltip: 'Remove',
              ),
            ],
          ),

          if (isItemExceeded) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Only $stockLimit available in stock',
              style: AppTypography.caption.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],

          const Divider(height: AppSpacing.lg),

          // Quantity controls and item total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Quantity stepper
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.outline),
                  borderRadius: BorderRadius.circular(AppRadii.button),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 16),
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      constraints: const BoxConstraints(),
                      onPressed: () => cubit.updateQuantity(item.product.id, item.quantity - 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                      child: Text(
                        '${item.quantity}',
                        style: AppTypography.body.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 16),
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      constraints: const BoxConstraints(),
                      onPressed: () => cubit.updateQuantity(item.product.id, item.quantity + 1),
                    ),
                  ],
                ),
              ),

              // Line total
              Text(
                '${item.totalEgp} EGP',
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutBottomBar(BuildContext context, CartState state) {
    final subtotal = state.subtotalEgp;
    final shipping = state.shippingFeeEgp;
    final total = state.totalEgp;
    final freeShippingThreshold = 500;
    final remainingForFreeShipping = freeShippingThreshold - subtotal;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Free Shipping Progress Tip
            if (remainingForFreeShipping > 0)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_shipping, size: 16, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Add $remainingForFreeShipping EGP more for FREE delivery in Egypt!',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline, size: 16, color: AppColors.success),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'You unlocked FREE Delivery!',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

            // Cost breakdown
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal', style: AppTypography.body),
                Text('$subtotal EGP', style: AppTypography.body),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Estimated Delivery', style: AppTypography.body),
                Text(
                  shipping == 0 ? 'FREE' : '$shipping EGP',
                  style: AppTypography.body.copyWith(
                    color: shipping == 0 ? AppColors.success : null,
                    fontWeight: shipping == 0 ? FontWeight.bold : null,
                  ),
                ),
              ],
            ),
            const Divider(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: AppTypography.h3),
                Text(
                  '$total EGP',
                  style: AppTypography.h2.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Proceed Button
            MbButton(
              label: 'Proceed to Checkout',
              icon: Icons.lock_outline,
              isLoading: state.status == CartStatus.validating,
              onPressed: () async {
                final isValid = await context.read<CartCubit>().validateStock();
                if (!context.mounted) return;
                if (isValid) {
                  context.push(AppRoutes.checkout);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please adjust item quantities that exceed partner stock.'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmClearCart(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Are you sure you want to remove all items from your cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<CartCubit>().clearCart();
              Navigator.of(ctx).pop();
            },
            child: const Text('Clear All', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
