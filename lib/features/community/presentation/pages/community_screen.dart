import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_choice_chip.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../domain/entities/community_post.dart';
import '../cubit/community_cubit.dart';
import '../cubit/community_state.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _hashtags = [
    'All',
    '#SpeechDelay',
    '#SensoryPlay',
    '#Toddlers',
    '#SleepRoutine',
    '#PickyEater',
  ];

  @override
  void initState() {
    super.initState();
    context.read<CommunityCubit>().loadPosts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _typeColor(PostType type) {
    switch (type) {
      case PostType.question:
        return AppColors.calAppointment;
      case PostType.story:
        return AppColors.primary;
      case PostType.tip:
        return AppColors.success;
    }
  }

  String _typeLabel(PostType type) {
    switch (type) {
      case PostType.question:
        return 'Question';
      case PostType.story:
        return 'Mother Story';
      case PostType.tip:
        return 'Helpful Tip';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Mothers' Community"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<CommunityCubit>().loadPosts(),
            tooltip: 'Refresh Feed',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_comment_outlined),
        label: const Text('Ask or Share'),
        onPressed: () => context.push(AppRoutes.communityNew),
      ),
      body: BlocBuilder<CommunityCubit, CommunityState>(
        builder: (context, state) {
          return Column(
            children: [
              // Search input
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search topics, questions, advice...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              context.read<CommunityCubit>().search('');
                            },
                          )
                        : null,
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      borderSide: BorderSide(color: AppColors.outline),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      borderSide: BorderSide(color: AppColors.outline),
                    ),
                  ),
                  onChanged: (val) => context.read<CommunityCubit>().search(val),
                ),
              ),

              // Hashtags Filter Chips Horizontal Row
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  itemCount: _hashtags.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final tag = _hashtags[index];
                    final isSelected = state.selectedHashtag == tag;
                    return Center(
                      child: MbChoiceChip(
                        label: tag,
                        selected: isSelected,
                        onSelected: (_) {
                          context.read<CommunityCubit>().filterByHashtag(tag);
                        },
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: AppSpacing.xs),

              // Feed list
              Expanded(
                child: _buildFeedBody(context, state),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFeedBody(BuildContext context, CommunityState state) {
    if (state.status == CommunityStatus.loading && state.posts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.posts.isEmpty) {
      return Center(
        child: MbEmptyState(
          icon: Icons.forum_outlined,
          title: 'No Discussions Found',
          message: 'Be the first mother to share an experience or ask a question.',
          actionLabel: 'Create New Post',
          onAction: () => context.push(AppRoutes.communityNew),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<CommunityCubit>().loadPosts(),
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: state.posts.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final post = state.posts[index];
          return _buildPostCard(context, post);
        },
      ),
    );
  }

  Widget _buildPostCard(BuildContext context, CommunityPost post) {
    final typeColor = _typeColor(post.type);
    final cubit = context.read<CommunityCubit>();

    return InkWell(
      onTap: () => context.push(
        AppRoutes.communityPost.replaceAll(':id', post.id),
      ),
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: MbCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top author bar + type badge
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: post.isAnonymous
                      ? AppColors.textSecondary.withValues(alpha: 0.15)
                      : AppColors.primaryContainer,
                  child: Icon(
                    post.isAnonymous ? Icons.lock_outline : Icons.person_outline,
                    size: 18,
                    color: post.isAnonymous ? AppColors.textSecondary : AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.authorName,
                              style: AppTypography.body.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (post.isAnonymous) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppColors.textSecondary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Text(
                                'Private',
                                style: AppTypography.caption.copyWith(fontSize: 10),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        '${post.createdAt.day}/${post.createdAt.month}/${post.createdAt.year}',
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Text(
                    _typeLabel(post.type),
                    style: AppTypography.caption.copyWith(
                      color: typeColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Title
            Text(
              post.title,
              style: AppTypography.h3,
            ),
            const SizedBox(height: AppSpacing.xs),

            // Body snippet
            Text(
              post.body,
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.md),

            // Hashtags
            if (post.hashtags.isNotEmpty)
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: post.hashtags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Text(
                      tag,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),

            // Specialist Answer Banner (FR-20)
            if (post.hasSpecialistReply) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified, size: 16, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Verified Specialist Answered',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.primary),
                  ],
                ),
              ),
            ],

            const Divider(height: AppSpacing.lg),

            // Reactions row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        post.isLikedByMe ? Icons.favorite : Icons.favorite_border,
                        color: post.isLikedByMe ? AppColors.error : AppColors.textSecondary,
                        size: 20,
                      ),
                      constraints: const BoxConstraints(),
                      padding: EdgeInsets.zero,
                      onPressed: () => cubit.toggleLike(post.id),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '${post.likesCount}',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.bold,
                        color: post.isLikedByMe ? AppColors.error : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    const Icon(Icons.chat_bubble_outline, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '${post.replies.length} replies',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      'View Discussion',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
