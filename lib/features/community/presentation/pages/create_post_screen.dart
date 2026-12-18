import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../../domain/entities/community_post.dart';
import '../cubit/community_cubit.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  PostType _selectedType = PostType.question;
  bool _isAnonymous = false;
  final Set<String> _selectedHashtags = {'#Toddlers'};
  bool _isSubmitting = false;

  final List<String> _availableHashtags = [
    '#SpeechDelay',
    '#SensoryPlay',
    '#Toddlers',
    '#SleepRoutine',
    '#PickyEater',
    '#ScreenTime',
    '#PottyTraining',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Create Discussion'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Post Type Picker
              Text('Post Category', style: AppTypography.h3),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  _buildTypeChoice(PostType.question, 'Question', Icons.help_outline),
                  const SizedBox(width: AppSpacing.sm),
                  _buildTypeChoice(PostType.story, 'Mother Story', Icons.auto_stories_outlined),
                  const SizedBox(width: AppSpacing.sm),
                  _buildTypeChoice(PostType.tip, 'Helpful Tip', Icons.lightbulb_outline),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Title Field
              MbTextField(
                controller: _titleController,
                label: 'Title',
                hintText: 'e.g., What worked for your toddler speech stimulation?',
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please enter a title';
                  if (v.trim().length < 5) return 'Title must be at least 5 characters';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // Body Field
              Text('Description / Your Experience', style: AppTypography.body.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.xs),
              TextFormField(
                controller: _bodyController,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: 'Share your questions, daily routines, successes, or parenting challenges...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.input),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please describe your thoughts';
                  if (v.trim().length < 15) return 'Please provide a bit more context (min 15 chars)';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // Hashtags Selector
              Text('Select Relevant Topics', style: AppTypography.h3),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: _availableHashtags.map((tag) {
                  final isSelected = _selectedHashtags.contains(tag);
                  return FilterChip(
                    label: Text(tag),
                    selected: isSelected,
                    selectedColor: AppColors.primaryContainer,
                    checkmarkColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedHashtags.add(tag);
                        } else {
                          _selectedHashtags.remove(tag);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Anonymous Posting Toggle (FR-20)
              MbCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                color: _isAnonymous
                    ? AppColors.primaryContainer.withValues(alpha: 0.2)
                    : AppColors.surface,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: _isAnonymous
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : AppColors.surfaceMuted,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isAnonymous ? Icons.lock : Icons.lock_open,
                        color: _isAnonymous ? AppColors.primary : AppColors.textSecondary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Post Anonymously',
                            style: AppTypography.body.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Hides your name and child details from other mothers for privacy.',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isAnonymous,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) => setState(() => _isAnonymous = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Submit Button
              MbButton(
                label: 'Publish Discussion',
                icon: Icons.send_rounded,
                isLoading: _isSubmitting,
                onPressed: _handleSubmit,
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeChoice(PostType type, String label, IconData icon) {
    final isSelected = _selectedType == type;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedType = type),
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryContainer : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.outline,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    final post = await context.read<CommunityCubit>().createPost(
          title: title,
          body: body,
          type: _selectedType,
          hashtags: _selectedHashtags.toList(),
          isAnonymous: _isAnonymous,
          authorName: 'Nour El-Din',
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (post == null) {
      // Post was blocked by safety filter
      final errorMsg = context.read<CommunityCubit>().state.errorMessage ??
          'Your post violated community guidelines and could not be published.';
      _showSafetyBlockedDialog(errorMsg);
      return;
    }

    if (post.status == PostSafetyStatus.pendingReview) {
      // Under specialist moderation (FR-21)
      await _showPendingReviewDialog();
      if (mounted) {
        context.pop();
      }
    } else {
      // Approved and published
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Discussion published to the community!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  void _showSafetyBlockedDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: AppColors.error),
            SizedBox(width: AppSpacing.sm),
            Text('Safety Check Blocked'),
          ],
        ),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Edit Post'),
          ),
        ],
      ),
    );
  }

  Future<void> _showPendingReviewDialog() {
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.hourglass_top, color: AppColors.warning),
            SizedBox(width: AppSpacing.sm),
            Text('Submitted for Review'),
          ],
        ),
        content: const Text(
          'Your post contains medical or developmental claims. To keep all children safe, a licensed specialist moderator will review it within 24 hours before making it visible to other mothers.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Understood'),
          ),
        ],
      ),
    );
  }
}
