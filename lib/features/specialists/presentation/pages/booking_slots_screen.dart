import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../../children/presentation/cubit/children_cubit.dart';
import '../../domain/entities/specialist.dart';
import '../../domain/repositories/specialists_repository.dart';
import '../cubit/booking_flow_cubit.dart';
import '../cubit/booking_flow_state.dart';

class BookingSlotsScreen extends StatefulWidget {
  const BookingSlotsScreen({
    required this.specialistId,
    super.key,
  });

  final String specialistId;

  @override
  State<BookingSlotsScreen> createState() => _BookingSlotsScreenState();
}

class _BookingSlotsScreenState extends State<BookingSlotsScreen> {
  Specialist? _specialist;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSpecialist();
  }

  Future<void> _loadSpecialist() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final repo = getIt<SpecialistsRepository>();
    final result = await repo.getSpecialistById(widget.specialistId);

    result.when(
      success: (spec) {
        if (mounted) {
          setState(() {
            _specialist = spec;
            _isLoading = false;
          });

          final childrenState = context.read<ChildrenCubit>().state;
          final activeChild = childrenState.activeChild;

          context.read<BookingFlowCubit>().init(
                spec,
                childId: activeChild?.id ?? 'c_adam',
                childName: activeChild?.name ?? 'Adam',
              );
        }
      },
      failure: (failure) {
        if (mounted) {
          setState(() {
            _error = failure.message;
            _isLoading = false;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_error != null || _specialist == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Book Consultation')),
        body: Center(
          child: ErrorView(
            message: _error ?? 'Specialist not found',
            onRetry: _loadSpecialist,
          ),
        ),
      );
    }

    final spec = _specialist!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Book Consultation'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      bottomNavigationBar: BlocBuilder<BookingFlowCubit, BookingFlowState>(
        builder: (context, state) {
          final isReady = state.canProceedToConsent;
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
                label: 'Continue to Consent (Step 2 of 3)',
                onPressed: isReady
                    ? () => context
                        .push('/specialists/${spec.id}/book/consent')
                    : null,
              ),
            ),
          );
        },
      ),
      body: BlocBuilder<BookingFlowCubit, BookingFlowState>(
        builder: (context, state) {
          final cubit = context.read<BookingFlowCubit>();
          final childrenState = context.watch<ChildrenCubit>().state;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              _buildStepIndicator(1),
              const SizedBox(height: AppSpacing.lg),
              _buildSpecialistSnippet(spec),
              const SizedBox(height: AppSpacing.lg),
              _buildChildPicker(context, state, cubit, childrenState),
              const SizedBox(height: AppSpacing.lg),
              _buildFormatPicker(spec, state, cubit),
              const SizedBox(height: AppSpacing.lg),
              _buildSlotsPicker(spec, state, cubit),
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
        _buildStepBadge(1, 'Slots', currentStep >= 1),
        Expanded(
          child: Container(
            height: 2,
            color: currentStep >= 2 ? AppColors.primary : AppColors.outline,
          ),
        ),
        _buildStepBadge(2, 'Consent', currentStep >= 2),
        Expanded(
          child: Container(
            height: 2,
            color: currentStep >= 3 ? AppColors.primary : AppColors.outline,
          ),
        ),
        _buildStepBadge(3, 'Payment', currentStep >= 3),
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

  Widget _buildSpecialistSnippet(Specialist spec) {
    return MbCard(
      child: Row(
        children: [
          MbAvatar.fromName(name: spec.name, radius: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  spec.name,
                  style: AppTypography.h3,
                ),
                Text(
                  spec.title,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${spec.feeEgp} EGP / session',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildPicker(
    BuildContext context,
    BookingFlowState state,
    BookingFlowCubit cubit,
    ChildrenState childrenState,
  ) {
    return MbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('1. Which child is this consultation for?',
              style: AppTypography.h3),
          const SizedBox(height: AppSpacing.md),
          if (childrenState.children.isEmpty)
            Row(
              children: [
                _buildChildOption(
                  id: 'c_adam',
                  name: 'Adam',
                  age: '2y 4m',
                  isSelected: state.childId == 'c_adam',
                  onTap: () => cubit.selectChild('c_adam', 'Adam'),
                ),
                const SizedBox(width: AppSpacing.md),
                _buildChildOption(
                  id: 'c_lina',
                  name: 'Lina',
                  age: '4y 8m',
                  isSelected: state.childId == 'c_lina',
                  onTap: () => cubit.selectChild('c_lina', 'Lina'),
                ),
              ],
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: childrenState.children.map((c) {
                return _buildChildOption(
                  id: c.id,
                  name: c.name,
                  age: '${c.ageInMonths} mo',
                  isSelected: state.childId == c.id,
                  onTap: () => cubit.selectChild(c.id, c.name),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildChildOption({
    required String id,
    required String name,
    required String age,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 18,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTypography.label,
                ),
                Text(
                  age,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormatPicker(
    Specialist spec,
    BookingFlowState state,
    BookingFlowCubit cubit,
  ) {
    return MbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('2. Consultation Format', style: AppTypography.h3),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              if (spec.sessionFormats.contains('telehealth'))
                Expanded(
                  child: InkWell(
                    onTap: () => cubit.selectFormat('telehealth'),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: state.format == 'telehealth'
                            ? AppColors.primaryContainer.withValues(alpha: 0.5)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(
                          color: state.format == 'telehealth'
                              ? AppColors.primary
                              : AppColors.outline,
                          width: state.format == 'telehealth' ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.videocam_rounded,
                              color: state.format == 'telehealth'
                                  ? AppColors.primary
                                  : AppColors.textSecondary),
                          const SizedBox(height: 6),
                          Text(
                            'Video Telehealth',
                            style: AppTypography.label,
                          ),
                          const SizedBox(height: 2),
                          Text('Online call in-app',
                              style: AppTypography.caption),
                        ],
                      ),
                    ),
                  ),
                ),
              if (spec.sessionFormats.contains('telehealth') &&
                  spec.sessionFormats.contains('in_person'))
                const SizedBox(width: AppSpacing.md),
              if (spec.sessionFormats.contains('in_person'))
                Expanded(
                  child: InkWell(
                    onTap: () => cubit.selectFormat('in_person'),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: state.format == 'in_person'
                            ? AppColors.secondaryContainer.withValues(alpha: 0.5)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(
                          color: state.format == 'in_person'
                              ? AppColors.secondaryDark
                              : AppColors.outline,
                          width: state.format == 'in_person' ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.apartment_rounded,
                              color: state.format == 'in_person'
                                  ? AppColors.secondaryDark
                                  : AppColors.textSecondary),
                          const SizedBox(height: 6),
                          Text(
                            'In-Person Clinic',
                            style: AppTypography.label,
                          ),
                          const SizedBox(height: 2),
                          Text(spec.clinicLocation,
                              style: AppTypography.caption,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlotsPicker(
    Specialist spec,
    BookingFlowState state,
    BookingFlowCubit cubit,
  ) {
    final available = spec.availableSlots
        .where((s) => s.format == state.format || s.format == 'both')
        .toList();

    return MbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('3. Select Date & Time Slot', style: AppTypography.h3),
          const SizedBox(height: AppSpacing.md),
          if (available.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No available slots found for ${state.format == 'telehealth' ? 'telehealth' : 'in-person'}.',
                style: AppTypography.body
                    .copyWith(color: AppColors.textSecondary),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: available.map((slot) {
                final isSelected = state.slot?.id == slot.id;
                final dt = slot.dateTime;
                final dateStr =
                    '${_weekday(dt.weekday)}, ${dt.month}/${dt.day}';
                final timeStr = slot.formattedTimeRange;

                return InkWell(
                  onTap: () => cubit.selectSlot(slot),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.background,
                      borderRadius:
                          BorderRadius.circular(AppRadii.md),
                      border: Border.all(
                        color:
                            isSelected ? AppColors.primary : AppColors.outline,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          dateStr,
                          style: AppTypography.caption.copyWith(
                            color: isSelected
                                ? Colors.white70
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          timeStr,
                          style: AppTypography.label.copyWith(
                            fontSize: 12.5,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  String _weekday(int d) {
    switch (d) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }
}
