import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../cubit/booking_flow_cubit.dart';
import '../cubit/booking_flow_state.dart';

class BookingPaymentScreen extends StatefulWidget {
  const BookingPaymentScreen({
    required this.specialistId,
    super.key,
  });

  final String specialistId;

  @override
  State<BookingPaymentScreen> createState() => _BookingPaymentScreenState();
}

class _BookingPaymentScreenState extends State<BookingPaymentScreen> {
  final TextEditingController _accountController =
      TextEditingController(text: '01012345678');

  @override
  void dispose() {
    _accountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout & Escrow'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      bottomNavigationBar: BlocConsumer<BookingFlowCubit, BookingFlowState>(
        listener: (context, state) {
          if (state.status == BookingFlowStatus.success) {
            context.go('/specialists/${widget.specialistId}/book/confirmed');
          } else if (state.status == BookingFlowStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Booking failed'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final fee = state.specialist?.feeEgp ?? 0;
          final isSubmitting = state.status == BookingFlowStatus.submitting;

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
              child: MbButton.primary(
                label: isSubmitting
                    ? 'Securing Escrow Hold...'
                    : 'Confirm & Hold in Escrow ($fee EGP)',
                onPressed: isSubmitting
                    ? null
                    : () {
                        context
                            .read<BookingFlowCubit>()
                            .setPaymentAccount(_accountController.text.trim());
                        context.read<BookingFlowCubit>().confirmBooking();
                      },
              ),
            ),
          );
        },
      ),
      body: BlocBuilder<BookingFlowCubit, BookingFlowState>(
        builder: (context, state) {
          final cubit = context.read<BookingFlowCubit>();
          final spec = state.specialist;
          final slot = state.slot;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              _buildStepIndicator(3),
              const SizedBox(height: AppSpacing.lg),
              _buildEscrowProtectionBanner(),
              const SizedBox(height: AppSpacing.lg),
              _buildOrderSummary(state, spec, slot),
              const SizedBox(height: AppSpacing.lg),
              _buildPaymentMethodPicker(context, state, cubit),
              const SizedBox(height: AppSpacing.xxl),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStepIndicator(int currentStep) {
    return Row(
      children: [
        _buildStepBadge(1, 'Slots', true),
        Expanded(
          child: Container(
            height: 2,
            color: AppColors.primary,
          ),
        ),
        _buildStepBadge(2, 'Consent', true),
        Expanded(
          child: Container(
            height: 2,
            color: AppColors.primary,
          ),
        ),
        _buildStepBadge(3, 'Payment', true),
      ],
    );
  }

  Widget _buildStepBadge(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? AppColors.primary : AppColors.outline,
            ),
          ),
          child: Center(
            child: Text(
              '$step',
              style: TextStyle(
                color: isActive ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: isActive ? AppColors.primaryDark : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildEscrowProtectionBanner() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.secondaryDark.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_user_rounded,
              color: AppColors.secondaryDark, size: 28),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Escrow Protected Payment (FR-29)',
                  style: AppTypography.h3.copyWith(
                    color: AppColors.secondaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your fee is held securely in escrow and is disbursed to the specialist only after consultation concludes. Cancellations made >24 hours prior receive an immediate 100% refund.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(
    BookingFlowState state,
    dynamic spec,
    dynamic slot,
  ) {
    final fee = spec?.feeEgp ?? 0;
    final slotDate = slot != null
        ? '${slot.dateTime.year}-${slot.dateTime.month.toString().padLeft(2, '0')}-${slot.dateTime.day.toString().padLeft(2, '0')} • ${slot.formattedTimeRange}'
        : 'Selected Slot';

    return MbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Booking Summary', style: AppTypography.h3),
          const SizedBox(height: AppSpacing.md),
          _buildSummaryRow('Specialist', spec?.name ?? ''),
          _buildSummaryRow('Child', state.childName ?? ''),
          _buildSummaryRow(
              'Format',
              state.format == 'telehealth'
                  ? 'Video Telehealth'
                  : 'In-Person Clinic'),
          _buildSummaryRow('Date & Time', slotDate),
          _buildSummaryRow(
            'Clinical Record Consent',
            state.consentGranted ? 'Granted (Revocable)' : 'Declined',
          ),
          const Divider(height: 24),
          _buildSummaryRow('Consultation Fee', '$fee EGP'),
          _buildSummaryRow('Platform Booking Fee', '0 EGP (Waived)'),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Escrow Hold',
                  style: AppTypography.label),
              Text(
                '$fee EGP',
                style: AppTypography.h2.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTypography.caption
                  .copyWith(color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              style: AppTypography.label,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodPicker(
    BuildContext context,
    BookingFlowState state,
    BookingFlowCubit cubit,
  ) {
    return MbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Egyptian Payment Method', style: AppTypography.h3),
          const SizedBox(height: AppSpacing.md),
          _buildMethodOption(
            title: 'Vodafone Cash (Wallet)',
            subtitle: 'Direct transfer to MindBloom escrow wallet',
            icon: Icons.phone_android_rounded,
            isSelected: state.paymentMethod == 'Vodafone Cash',
            onTap: () {
              cubit.setPaymentMethod('Vodafone Cash');
              _accountController.text = '01012345678';
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildMethodOption(
            title: 'InstaPay (CBE National Network)',
            subtitle: 'Instant bank-to-bank escrow transfer',
            icon: Icons.account_balance_rounded,
            isSelected: state.paymentMethod == 'InstaPay',
            onTap: () {
              cubit.setPaymentMethod('InstaPay');
              _accountController.text = 'mindbloom@instapay';
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildMethodOption(
            title: 'Credit / Debit Card',
            subtitle: 'Visa, Mastercard or Meeza',
            icon: Icons.credit_card_rounded,
            isSelected: state.paymentMethod == 'Credit Card',
            onTap: () {
              cubit.setPaymentMethod('Credit Card');
              _accountController.text = '4111 •••• •••• 1111';
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          MbTextField(
            controller: _accountController,
            label: state.paymentMethod == 'Vodafone Cash'
                ? 'Vodafone Cash Mobile Number'
                : state.paymentMethod == 'InstaPay'
                    ? 'InstaPay IPA Address / Phone'
                    : 'Card Number',
            hint: 'Enter payment details',
          ),
        ],
      ),
    );
  }

  Widget _buildMethodOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryContainer.withValues(alpha: 0.5)
              : AppColors.background,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.outline,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.label,
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
