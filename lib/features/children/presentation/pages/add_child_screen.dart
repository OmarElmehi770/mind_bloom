import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/age_calculator.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_choice_chip.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../domain/entities/child.dart';
import '../cubit/add_child_cubit.dart';
import '../cubit/add_child_state.dart';
import '../cubit/children_cubit.dart';

class AddChildScreen extends StatelessWidget {
  const AddChildScreen({super.key, this.isFirstChild = true});

  final bool isFirstChild;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AddChildCubit>(),
      child: _AddChildForm(isFirstChild: isFirstChild),
    );
  }
}

class _AddChildForm extends StatefulWidget {
  const _AddChildForm({required this.isFirstChild});

  final bool isFirstChild;

  @override
  State<_AddChildForm> createState() => _AddChildFormState();
}

class _AddChildFormState extends State<_AddChildForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _picker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        if (mounted) {
          context.read<AddChildCubit>().setPhoto(bytes);
        }
      }
    } catch (_) {}
  }

  Future<void> _pickDob(DateTime? current) async {
    final now = DateTime.now();
    final initialDate = current ?? DateTime(now.year - 2, now.month, now.day);
    final firstDate = DateTime(now.year - 8, now.month, now.day);
    final lastDate = now;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'Select Date of Birth (Ages 0–8)',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme
              .copyWith(primary: AppColors.primary, onPrimary: Colors.white),
        ),
        child: child!,
      ),
    );

    if (picked != null && mounted) {
      context.read<AddChildCubit>().setDateOfBirth(picked);
    }
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final authState = context.read<AuthCubit>().state;
      final parentId = authState is AuthSuccess
          ? authState.user.id
          : 'u_demo_sara';
      context.read<AddChildCubit>().submit(
        parentId: parentId,
        name: _nameController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: widget.isFirstChild
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () => context.pop(),
              ),
        title: Text(
          widget.isFirstChild ? 'Welcome to MindBloom' : 'Add Child Profile',
        ),
      ),
      body: BlocConsumer<AddChildCubit, AddChildState>(
        listener: (context, state) {
          if (state is AddChildSuccess) {
            context.read<ChildrenCubit>().addChildToList(state.child);
            if (widget.isFirstChild) {
              context.go(AppRoutes.home);
            } else {
              context.pop();
            }
          }
        },
        builder: (context, state) {
          final cubit = context.read<AddChildCubit>();
          final dobLabel = cubit.dateOfBirth == null
              ? 'Select date of birth'
              : DateFormat('MMMM d, yyyy').format(cubit.dateOfBirth!);

          final ageDescription = cubit.dateOfBirth != null
              ? '${AgeCalculator.describe(cubit.dateOfBirth!)} (${AgeCalculator.bandFor(cubit.dateOfBirth!).label})'
              : null;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      widget.isFirstChild
                          ? 'Tell Us About Your Child'
                          : 'New Child Profile',
                      style: AppTypography.h1,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'This helps Bloom AI tailor milestone expectations and diagnostic games to their exact age.',
                      style: AppTypography.bodyLarge.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _pickPhoto,
                            child: Stack(
                              children: [
                                MbAvatar(
                                  initial: _nameController.text.trim().isEmpty
                                      ? '?'
                                      : _nameController.text
                                            .trim()
                                            .characters
                                            .first
                                            .toUpperCase(),
                                  photoBytes: cubit.photoBytes,
                                  size: 96,
                                  colorIndex: 0,
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            cubit.photoBytes != null
                                ? 'Change photo'
                                : 'Add photo (optional)',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    if (state is AddChildError) ...[
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.errorContainer,
                          borderRadius: BorderRadius.circular(AppRadii.chip),
                        ),
                        child: Text(
                          state.message,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],

                    MbTextField(
                      controller: _nameController,
                      label: 'Child\'s Name or Nickname',
                      hint: 'e.g. Adam',
                      isRequired: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.child_care_rounded,
                      validator: (v) =>
                          Validators.name(v, field: 'Child\'s name'),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    MbFieldLabel('Date of Birth', isRequired: true),
                    const SizedBox(height: AppSpacing.sm),
                    InkWell(
                      borderRadius: BorderRadius.circular(AppRadii.input),
                      onTap: () => _pickDob(cubit.dateOfBirth),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.lg,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadii.input),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dobLabel,
                                    style: AppTypography.bodyLarge.copyWith(
                                      color: cubit.dateOfBirth == null
                                          ? AppColors.textSecondary
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  if (ageDescription != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      ageDescription,
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.primaryDark,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_drop_down_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    MbFieldLabel('Biological Sex', isRequired: true),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Required for developmental and pediatric growth curve calibration.',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: MbChoiceChip(
                            label: 'Boy',
                            icon: Icons.male_rounded,
                            selected: cubit.sex == BiologicalSex.male,
                            onSelected: (_) => context
                                .read<AddChildCubit>()
                                .setSex(BiologicalSex.male),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: MbChoiceChip(
                            label: 'Girl',
                            icon: Icons.female_rounded,
                            selected: cubit.sex == BiologicalSex.female,
                            onSelected: (_) => context
                                .read<AddChildCubit>()
                                .setSex(BiologicalSex.female),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    MbButton(
                      label: widget.isFirstChild
                          ? 'Complete & Start Exploring'
                          : 'Save Profile',
                      isLoading: state is AddChildLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
