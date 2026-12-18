import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../../domain/entities/product.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _recipientController = TextEditingController(text: 'Nour El-Din');
  final _phoneController = TextEditingController(text: '01012345678');
  final _streetController = TextEditingController(text: '14 Al-Gezira St, Zamalek, Apt 5B');
  final _cityController = TextEditingController(text: 'Cairo');
  final _postalController = TextEditingController(text: '11561');

  String _selectedPaymentMethod = 'vodafone_cash'; // 'vodafone_cash', 'instapay', 'card', 'cash_on_delivery'

  @override
  void dispose() {
    _recipientController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _postalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout & Delivery'),
      ),
      body: BlocConsumer<CartCubit, CartState>(
        listener: (context, state) {
          if (state.status == CartStatus.success && state.lastCreatedOrder != null) {
            final orderId = state.lastCreatedOrder!.id;
            context.go(AppRoutes.home);
            context.push(
              AppRoutes.orderDetail.replaceAll(':id', orderId),
            );
          } else if (state.status == CartStatus.failure && state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.items.isEmpty && state.lastCreatedOrder == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.textSecondary),
                  const SizedBox(height: AppSpacing.md),
                  Text('No items to checkout', style: AppTypography.h3),
                  const SizedBox(height: AppSpacing.md),
                  MbButton(
                    label: 'Go to Marketplace',
                    onPressed: () {
                      context.go(AppRoutes.home);
                      context.push(AppRoutes.marketplace);
                    },
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section 1: Delivery Address in Egypt
                  Text('Delivery Address (Egypt)', style: AppTypography.h3),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'All packages are shipped via local tracked courier across Egypt.',
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  MbCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        MbTextField(
                          controller: _recipientController,
                          label: 'Recipient Full Name',
                          hintText: 'e.g. Nour El-Din',
                          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        MbTextField(
                          controller: _phoneController,
                          label: 'Phone Number (Egypt)',
                          hintText: 'e.g. 01012345678',
                          keyboardType: TextInputType.phone,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Phone number required';
                            if (!RegExp(r'^(01)[0-2,5]{1}[0-9]{8}$').hasMatch(v.trim())) {
                              return 'Enter valid Egyptian mobile number (01X...)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        MbTextField(
                          controller: _streetController,
                          label: 'Street & Building / Apartment',
                          hintText: 'e.g. 14 Al-Gezira St, Apt 5B',
                          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: MbTextField(
                                controller: _cityController,
                                label: 'City / Governorate',
                                hintText: 'Cairo, Giza, Alexandria...',
                                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              flex: 1,
                              child: MbTextField(
                                controller: _postalController,
                                label: 'Postal Code',
                                hintText: '11561',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Section 2: Payment Method
                  Text('Payment Method', style: AppTypography.h3),
                  const SizedBox(height: AppSpacing.md),

                  _buildPaymentOption(
                    id: 'vodafone_cash',
                    title: 'Vodafone Cash',
                    subtitle: 'Pay directly via Egypt mobile wallet (010...)',
                    icon: Icons.phone_android,
                    accentColor: const Color(0xFFE60000),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _buildPaymentOption(
                    id: 'instapay',
                    title: 'InstaPay (IPN)',
                    subtitle: 'Instant secure bank transfer via Egypt Instant Payment Network',
                    icon: Icons.bolt,
                    accentColor: const Color(0xFF5A2E8A),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _buildPaymentOption(
                    id: 'card',
                    title: 'Credit / Debit Card',
                    subtitle: 'Visa, MasterCard, Meeza',
                    icon: Icons.credit_card,
                    accentColor: AppColors.primary,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _buildPaymentOption(
                    id: 'cash_on_delivery',
                    title: 'Cash on Delivery (COD)',
                    subtitle: 'Pay in cash upon doorstep delivery',
                    icon: Icons.payments_outlined,
                    accentColor: AppColors.success,
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Section 3: Order Summary
                  Text('Order Review', style: AppTypography.h3),
                  const SizedBox(height: AppSpacing.md),

                  MbCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        ...state.items.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.quantity}x ${item.product.name}',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${item.totalEgp} EGP',
                                    style: AppTypography.caption.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                        const Divider(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Subtotal', style: AppTypography.body),
                            Text('${state.subtotalEgp} EGP', style: AppTypography.body),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Delivery', style: AppTypography.body),
                            Text(
                              state.shippingFeeEgp == 0 ? 'FREE' : '${state.shippingFeeEgp} EGP',
                              style: AppTypography.body.copyWith(
                                color: state.shippingFeeEgp == 0 ? AppColors.success : null,
                                fontWeight: state.shippingFeeEgp == 0 ? FontWeight.bold : null,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total Amount', style: AppTypography.h3),
                            Text(
                              '${state.totalEgp} EGP',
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
                  const SizedBox(height: AppSpacing.xl),

                  // Place Order Button
                  MbButton(
                    label: 'Confirm & Place Order (${state.totalEgp} EGP)',
                    icon: Icons.check_circle_outline,
                    isLoading: state.status == CartStatus.checkingOut,
                    onPressed: () => _handlePlaceOrder(context),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentOption({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
  }) {
    final isSelected = _selectedPaymentMethod == id;

    return InkWell(
      onTap: () => setState(() => _selectedPaymentMethod = id),
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? accentColor.withValues(alpha: 0.08) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: isSelected ? accentColor : AppColors.outline,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Icon(icon, color: accentColor, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isSelected ? accentColor : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? accentColor : AppColors.textSecondary,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accentColor,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  void _handlePlaceOrder(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final address = DeliveryAddress(
      fullName: _recipientController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      governorate: 'Cairo',
      cityArea: _cityController.text.trim(),
      streetAddress: _streetController.text.trim(),
    );

    context.read<CartCubit>().checkout(
          address: address,
          paymentMethod: _selectedPaymentMethod,
        );
  }
}
