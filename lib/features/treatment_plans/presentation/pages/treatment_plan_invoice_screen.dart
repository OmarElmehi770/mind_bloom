import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_badges.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../../../calendar/presentation/cubit/calendar_cubit.dart';
import '../../../specialists/presentation/cubit/my_bookings_cubit.dart';
import '../../domain/entities/treatment_plan.dart';
import '../cubit/treatment_plans_cubit.dart';
import '../cubit/treatment_plans_state.dart';

class TreatmentPlanInvoiceScreen extends StatefulWidget {
  const TreatmentPlanInvoiceScreen({
    required this.planId,
    super.key,
  });

  final String planId;

  @override
  State<TreatmentPlanInvoiceScreen> createState() =>
      _TreatmentPlanInvoiceScreenState();
}

class _TreatmentPlanInvoiceScreenState
    extends State<TreatmentPlanInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _referenceController = TextEditingController(
    text: 'TX-MB-${DateTime.now().millisecondsSinceEpoch}',
  );
  String _selectedMethod = 'VODAFONE_CASH';

  @override
  void initState() {
    super.initState();
    context.read<TreatmentPlansCubit>().loadInvoice(widget.planId);
  }

  @override
  void dispose() {
    _referenceController.dispose();
    super.dispose();
  }

  TreatmentPlan? _resolvePlan(TreatmentPlansState state) {
    if (state.selectedPlan?.id == widget.planId) {
      return state.selectedPlan;
    }
    for (final p in state.plans) {
      if (p.id == widget.planId) return p;
    }
    return null;
  }

  TreatmentInvoice? _resolveInvoice(
    TreatmentPlansState state,
    TreatmentPlan? plan,
  ) {
    if (state.activeInvoice?.treatmentPlanId == widget.planId) {
      return state.activeInvoice;
    }
    return plan?.invoice;
  }

  Future<void> _handlePay(
    BuildContext context,
    TreatmentInvoice invoice,
  ) async {
    if (!(_formKey.currentState?.validate() ?? true)) return;
    final ref = _referenceController.text.trim();
    final cubit = context.read<TreatmentPlansCubit>();
    CalendarCubit? calendarCubit;
    MyBookingsCubit? bookingsCubit;
    try {
      calendarCubit = context.read<CalendarCubit>();
    } catch (_) {}
    try {
      bookingsCubit = context.read<MyBookingsCubit>();
    } catch (_) {}

    final ok = await cubit.payPlan(
      planId: widget.planId,
      paymentMethod: _selectedMethod,
      transactionReference: ref.isEmpty ? 'TX-MB-MANUAL' : ref,
    );
    if (ok) {
      await calendarCubit?.loadEvents();
      await bookingsCubit?.loadBookings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TreatmentPlansCubit, TreatmentPlansState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
          context.read<TreatmentPlansCubit>().clearMessages();
        } else if (state.actionSuccessMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionSuccessMessage!),
              backgroundColor: AppColors.success,
            ),
          );
          context.read<TreatmentPlansCubit>().clearMessages();
        }
      },
      builder: (context, state) {
        final plan = _resolvePlan(state);
        final invoice = _resolveInvoice(state, plan);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Plan Invoice & Payment'),
            backgroundColor: AppColors.surface,
            elevation: 0,
          ),
          bottomNavigationBar: invoice == null || invoice.isPaid
              ? null
              : _buildPayBottomBar(context, state, invoice),
          body: Builder(
            builder: (context) {
              if (state.isLoadingInvoice && invoice == null) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              if (invoice == null) {
                return ErrorView(
                  message: state.errorMessage ??
                      'Invoice is not available for this plan yet.',
                  onRetry: () => context
                      .read<TreatmentPlansCubit>()
                      .loadInvoice(widget.planId),
                );
              }

              return Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    _buildInvoiceSummaryCard(invoice, plan),
                    const SizedBox(height: AppSpacing.lg),
                    if (invoice.isPaid)
                      _buildPaidReceiptCard(context, invoice)
                    else
                      _buildPaymentMethodPicker(),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildInvoiceSummaryCard(
    TreatmentInvoice invoice,
    TreatmentPlan? plan,
  ) {
    final isPaid = invoice.isPaid;
    return MbCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Invoice Number', style: AppTypography.caption),
                    Text(
                      invoice.invoiceNumber,
                      style: AppTypography.h3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              MbBadge(
                label: isPaid ? 'Paid' : invoice.paymentStatus,
                foreground: isPaid ? AppColors.success : AppColors.amber700,
                background: isPaid
                    ? AppColors.successContainer
                    : AppColors.warningContainer,
                icon: isPaid
                    ? Icons.verified_rounded
                    : Icons.pending_actions_rounded,
              ),
            ],
          ),
          const Divider(height: AppSpacing.xl),
          if (plan != null) ...[
            _InvoiceRow(label: 'Treatment Plan', value: plan.title),
            _InvoiceRow(label: 'Specialist', value: plan.specialistName),
            _InvoiceRow(label: 'Child', value: plan.childName),
          ],
          _InvoiceRow(
            label: 'Sessions',
            value:
                '${invoice.sessionCount} × ${invoice.sessionFee} ${invoice.currency}',
          ),
          _InvoiceRow(
            label: 'Subtotal',
            value: '${invoice.subtotal} ${invoice.currency}',
          ),
          if (invoice.discount > 0)
            _InvoiceRow(
              label: 'Discount',
              value: '-${invoice.discount} ${invoice.currency}',
            ),
          const Divider(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Due', style: AppTypography.h3),
              Text(
                '${invoice.totalAmount} ${invoice.currency}',
                style: AppTypography.h2.copyWith(color: AppColors.primaryDark),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodPicker() {
    return MbCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Egyptian Payment Method', style: AppTypography.h3),
          const SizedBox(height: AppSpacing.md),
          _PaymentOptionTile(
            title: 'Vodafone Cash',
            subtitle: 'Pay from your mobile wallet',
            icon: Icons.phone_android_rounded,
            isSelected: _selectedMethod == 'VODAFONE_CASH',
            onTap: () => setState(() => _selectedMethod = 'VODAFONE_CASH'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _PaymentOptionTile(
            title: 'InstaPay',
            subtitle: 'Instant CBE bank-to-bank transfer',
            icon: Icons.account_balance_rounded,
            isSelected: _selectedMethod == 'INSTAPAY',
            onTap: () => setState(() => _selectedMethod = 'INSTAPAY'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _PaymentOptionTile(
            title: 'Card',
            subtitle: 'Visa, Mastercard or Meeza',
            icon: Icons.credit_card_rounded,
            isSelected: _selectedMethod == 'CARD',
            onTap: () => setState(() => _selectedMethod = 'CARD'),
          ),
          const SizedBox(height: AppSpacing.lg),
          MbTextField(
            controller: _referenceController,
            label: 'Transaction Reference',
            hint: 'e.g. TX-MB-001',
            isRequired: true,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please enter a transaction reference'
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildPaidReceiptCard(BuildContext context, TreatmentInvoice invoice) {
    final latestPayment =
        invoice.payments.isNotEmpty ? invoice.payments.last : null;
    final paidAt = latestPayment?.paidAt ?? invoice.paidAt;
    final fmt = DateFormat('MMM d, y · hh:mm a');

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.successContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.success),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Payment Confirmed & Sessions Activated',
                  style: AppTypography.h3.copyWith(color: AppColors.success),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (latestPayment != null) ...[
            _InvoiceRow(
              label: 'Payment Method',
              value: latestPayment.paymentMethod,
            ),
            _InvoiceRow(
              label: 'Reference',
              value: latestPayment.transactionReference,
            ),
          ],
          if (paidAt != null)
            _InvoiceRow(
              label: 'Paid On',
              value: fmt.format(paidAt.toLocal()),
            ),
          const SizedBox(height: AppSpacing.md),
          MbButton.primary(
            label: 'View Sessions in Calendar',
            icon: Icons.calendar_month_rounded,
            onPressed: () => context.go(AppRoutes.calendar),
          ),
        ],
      ),
    );
  }

  Widget _buildPayBottomBar(
    BuildContext context,
    TreatmentPlansState state,
    TreatmentInvoice invoice,
  ) {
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
          label: state.isSubmittingAction
              ? 'Confirming Payment...'
              : 'Pay Now (${invoice.totalAmount} ${invoice.currency})',
          icon: Icons.lock_outline_rounded,
          isLoading: state.isSubmittingAction,
          onPressed: state.isSubmittingAction
              ? null
              : () => _handlePay(context, invoice),
        ),
      ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(width: AppSpacing.md),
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
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
                  Text(title, style: AppTypography.label),
                  Text(
                    subtitle,
                    style: AppTypography.caption,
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
