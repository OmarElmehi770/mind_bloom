import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../domain/entities/product.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<OrdersCubit>().loadOrderDetail(widget.orderId);
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'processing':
        return AppColors.warning;
      case 'shipped':
        return AppColors.calAppointment;
      case 'delivered':
        return AppColors.success;
      case 'cancelled':
      default:
        return AppColors.error;
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'processing':
        return 'Order Processing';
      case 'shipped':
        return 'Shipped & In Transit';
      case 'delivered':
        return 'Delivered Successfully';
      case 'cancelled':
      default:
        return 'Order Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Order #${widget.orderId}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<OrdersCubit>().loadOrderDetail(widget.orderId),
            tooltip: 'Refresh Status',
          ),
        ],
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          final order = state.selectedOrder?.id == widget.orderId
              ? state.selectedOrder
              : state.orders.where((o) => o.id == widget.orderId).firstOrNull;

          if (order == null) {
            return Center(
              child: MbEmptyState(
                icon: Icons.error_outline,
                title: 'Order Not Found',
                message: 'Could not load details for order #${widget.orderId}',
                actionLabel: 'Back to Orders',
                onAction: () => context.pop(),
              ),
            );
          }

          final statusColor = _statusColor(order.status);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Status Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          order.isDelivered
                              ? Icons.check_circle
                              : order.isShipped
                                  ? Icons.local_shipping
                                  : Icons.hourglass_top,
                          color: statusColor,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _statusLabel(order.status),
                              style: AppTypography.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Placed: ${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Tracking Steps Stepper (FR-35)
                if (order.trackingSteps.isNotEmpty) ...[
                  Text('Delivery Timeline', style: AppTypography.h3),
                  const SizedBox(height: AppSpacing.sm),
                  MbCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        for (int i = 0; i < order.trackingSteps.length; i++)
                          _buildTimelineStep(
                            step: order.trackingSteps[i],
                            isLast: i == order.trackingSteps.length - 1,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // Post-Delivery Review Action (FR-35)
                if (order.isDelivered) ...[
                  if (order.isReviewed)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified, color: AppColors.success, size: 22),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              'Thank you for your feedback! Your review helps other mothers choose the best tools.',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    MbCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      color: AppColors.primaryContainer.withValues(alpha: 0.2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.rate_review_outlined, color: AppColors.primary),
                              const SizedBox(width: AppSpacing.sm),
                              Text('How was your purchase?', style: AppTypography.h3),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Your item was delivered! Please rate and leave a quick review to help the community.',
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          MbButton(
                            label: 'Leave a Review',
                            icon: Icons.star_rate_rounded,
                            onPressed: () => _openReviewDialog(context, order),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // Purchased Items Breakdown
                Text('Items in Order', style: AppTypography.h3),
                const SizedBox(height: AppSpacing.sm),
                MbCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      for (final item in order.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(AppRadii.sm),
                                ),
                                child: const Icon(Icons.category, color: AppColors.primary, size: 22),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.productName,
                                      style: AppTypography.body.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Qty: ${item.quantity} · ${item.priceEgp} EGP each',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${item.totalEgp} EGP',
                                style: AppTypography.body.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: AppSpacing.lg),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Delivery Fee', style: AppTypography.caption),
                          Text(
                            order.shippingFeeEgp == 0 ? 'FREE' : '${order.shippingFeeEgp} EGP',
                            style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Paid', style: AppTypography.h3),
                          Text(
                            '${order.totalEgp} EGP',
                            style: AppTypography.h2.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Delivery & Payment Details Card
                Text('Delivery & Payment Details', style: AppTypography.h3),
                const SizedBox(height: AppSpacing.sm),
                MbCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                        icon: Icons.person_outline,
                        label: 'Recipient',
                        value: order.deliveryAddress.fullName,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _buildDetailRow(
                        icon: Icons.phone_outlined,
                        label: 'Phone',
                        value: order.deliveryAddress.phoneNumber,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _buildDetailRow(
                        icon: Icons.location_on_outlined,
                        label: 'Address',
                        value:
                            '${order.deliveryAddress.streetAddress}, ${order.deliveryAddress.cityArea}, ${order.deliveryAddress.governorate}',
                      ),
                      const Divider(height: AppSpacing.md),
                      _buildDetailRow(
                        icon: Icons.payment_outlined,
                        label: 'Payment Method',
                        value: _formatPaymentMethod(order.paymentMethod),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimelineStep({
    required TrackingStep step,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              step.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
              color: step.isDone ? AppColors.success : AppColors.outline,
              size: 20,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: step.isDone ? AppColors.success : AppColors.outline,
              ),
          ],
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      step.title,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.bold,
                        color: step.isDone ? AppColors.textPrimary : AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      step.timestamp,
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                Text(
                  step.description,
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.sm),
        Text('$label: ', style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            value,
            style: AppTypography.caption.copyWith(color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }

  String _formatPaymentMethod(String method) {
    switch (method) {
      case 'vodafone_cash':
        return 'Vodafone Cash (Egypt)';
      case 'instapay':
        return 'InstaPay (IPN)';
      case 'card':
        return 'Credit / Debit Card';
      case 'cash_on_delivery':
        return 'Cash on Delivery';
      default:
        return method;
    }
  }

  void _openReviewDialog(BuildContext context, Order order) {
    double selectedRating = 5.0;
    final commentController = TextEditingController();
    final firstProduct = order.items.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                top: AppSpacing.lg,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Review Product', style: AppTypography.h3),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                  Text(
                    'For: ${firstProduct.productName}',
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Star rating picker
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        final starValue = index + 1.0;
                        return IconButton(
                          icon: Icon(
                            selectedRating >= starValue
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: const Color(0xFFF59E0B),
                            size: 36,
                          ),
                          onPressed: () => setModalState(() => selectedRating = starValue),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Comment field
                  TextField(
                    controller: commentController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Your Experience',
                      hintText: 'How has this helped your child develop?',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadii.input),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  MbButton(
                    label: 'Submit Review',
                    icon: Icons.send,
                    onPressed: () async {
                      final comment = commentController.text.trim();
                      if (comment.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a review comment.')),
                        );
                        return;
                      }

                      Navigator.of(sheetContext).pop();

                      final success = await context.read<OrdersCubit>().submitReview(
                            productId: firstProduct.productId,
                            orderId: order.id,
                            rating: selectedRating,
                            comment: comment,
                            authorName: 'Verified Mother',
                          );

                      if (context.mounted && success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Review submitted successfully! Thank you.'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
