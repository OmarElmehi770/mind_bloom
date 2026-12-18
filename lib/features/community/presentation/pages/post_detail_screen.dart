import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_badges.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../domain/entities/community_post.dart';
import '../cubit/community_cubit.dart';
import '../cubit/community_state.dart';

class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({
    super.key,
    required this.postId,
  });

  final String postId;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final TextEditingController _replyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<CommunityCubit>().loadPostDetail(widget.postId);
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Discussion'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (val) {
              if (val == 'report') {
                _showReportDialog(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(Icons.flag_outlined, size: 18, color: AppColors.error),
                    SizedBox(width: AppSpacing.sm),
                    Text('Report Post', style: TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: BlocBuilder<CommunityCubit, CommunityState>(
        builder: (context, state) {
          final post = state.selectedPost?.id == widget.postId
              ? state.selectedPost
              : state.posts.where((p) => p.id == widget.postId).firstOrNull;

          if (post == null) {
            if (state.status == CommunityStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Center(
              child: MbEmptyState(
                icon: Icons.error_outline,
                title: 'Post not found',
                message: 'This post may have been removed or reported.',
                actionLabel: 'Back to Community',
                onAction: () => context.pop(),
              ),
            );
          }

          final cubit = context.read<CommunityCubit>();
          final specialistReplies = post.replies.where((r) => r.isSpecialist).toList();
          final regularReplies = post.replies.where((r) => !r.isSpecialist).toList();

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Post Header Card
                      MbCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Author Row
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: post.isAnonymous
                                      ? AppColors.textSecondary.withValues(alpha: 0.15)
                                      : AppColors.primaryContainer,
                                  child: Icon(
                                    post.isAnonymous ? Icons.lock_outline : Icons.person_outline,
                                    size: 20,
                                    color: post.isAnonymous
                                        ? AppColors.textSecondary
                                        : AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        post.authorName,
                                        style: AppTypography.body.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Posted on ${post.createdAt.day}/${post.createdAt.month}/${post.createdAt.year}',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),

                            // Post Title
                            Text(
                              post.title,
                              style: AppTypography.h2,
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            // Post Full Body
                            Text(
                              post.body,
                              style: AppTypography.body.copyWith(
                                height: 1.5,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),

                            // Hashtags
                            if (post.hashtags.isNotEmpty)
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: post.hashtags.map((tag) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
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

                            const Divider(height: AppSpacing.lg),

                            // Post Like & Reaction Stats
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton.icon(
                                  icon: Icon(
                                    post.isLikedByMe ? Icons.favorite : Icons.favorite_border,
                                    color: post.isLikedByMe ? AppColors.error : AppColors.textSecondary,
                                  ),
                                  label: Text(
                                    '${post.likesCount} Likes',
                                    style: TextStyle(
                                      color: post.isLikedByMe ? AppColors.error : AppColors.textSecondary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  onPressed: () => cubit.toggleLike(post.id),
                                ),
                                Text(
                                  '${post.replies.length} replies',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Specialist Verified Answers Section (FR-20)
                      if (specialistReplies.isNotEmpty) ...[
                        Row(
                          children: [
                            const Icon(Icons.verified, color: AppColors.primary, size: 20),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'Specialist Answers (${specialistReplies.length})',
                              style: AppTypography.h3,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ...specialistReplies.map((reply) => _buildSpecailistReplyCard(reply, post.id)),
                        const SizedBox(height: AppSpacing.lg),
                      ],

                      // Community Mothers Replies Section
                      Text(
                        'Community Replies (${regularReplies.length})',
                        style: AppTypography.h3,
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      if (regularReplies.isEmpty && specialistReplies.isEmpty)
                        MbCard(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Center(
                            child: Text(
                              'No responses yet. Share your experience below!',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        )
                      else
                        ...regularReplies.map((reply) => _buildRegularReplyCard(reply, post.id)),

                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
              ),

              // Bottom sticky Reply Input Composer
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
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
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _replyController,
                          maxLines: null,
                          keyboardType: TextInputType.multiline,
                          decoration: InputDecoration(
                            hintText: 'Share advice or empathetic words...',
                            hintStyle: AppTypography.caption,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                              borderSide: BorderSide(color: AppColors.outline),
                            ),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton(
                        icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                        onPressed: () async {
                          final text = _replyController.text.trim();
                          if (text.isEmpty) return;

                          _replyController.clear();
                          final success = await cubit.addReply(post.id, text);
                          if (context.mounted && success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Reply posted to discussion!'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSpecailistReplyCard(PostReply reply, String postId) {
    final cubit = context.read<CommunityCubit>();

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary,
                child: const Icon(Icons.medical_services_outlined, color: Colors.white, size: 18),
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
                            reply.authorName,
                            style: AppTypography.body.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        const VerifiedBadge(),
                      ],
                    ),
                    if (reply.specialistTitle != null)
                      Text(
                        reply.specialistTitle!,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: const Text(
                  'Specialist',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Specialist Body
          Text(
            reply.body,
            style: AppTypography.body.copyWith(
              height: 1.45,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Helpful voting button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${reply.createdAt.day}/${reply.createdAt.month}/${reply.createdAt.year}',
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
              InkWell(
                onTap: () => cubit.toggleHelpful(postId, reply.id),
                borderRadius: BorderRadius.circular(AppRadii.sm),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: reply.isMarkedHelpful
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    border: Border.all(
                      color: reply.isMarkedHelpful ? AppColors.primary : AppColors.outline,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        reply.isMarkedHelpful ? Icons.thumb_up : Icons.thumb_up_outlined,
                        size: 14,
                        color: reply.isMarkedHelpful ? AppColors.primary : AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Helpful (${reply.helpfulVotes})',
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.bold,
                          color: reply.isMarkedHelpful ? AppColors.primary : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRegularReplyCard(PostReply reply, String postId) {
    final cubit = context.read<CommunityCubit>();

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.primaryContainer,
                child: Text(
                  reply.authorName.isNotEmpty ? reply.authorName[0].toUpperCase() : 'M',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  reply.authorName,
                  style: AppTypography.body.copyWith(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              Text(
                '${reply.createdAt.day}/${reply.createdAt.month}',
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            reply.body,
            style: AppTypography.caption.copyWith(
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () => cubit.toggleHelpful(postId, reply.id),
                child: Row(
                  children: [
                    Icon(
                      reply.isMarkedHelpful ? Icons.thumb_up : Icons.thumb_up_outlined,
                      size: 13,
                      color: reply.isMarkedHelpful ? AppColors.primary : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${reply.helpfulVotes}',
                      style: AppTypography.caption.copyWith(
                        color: reply.isMarkedHelpful ? AppColors.primary : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Discussion'),
        content: const Text(
          'Our licensed moderators will review this post for unsafe medical claims, harassment, or violations within 2 hours.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Report submitted. Thank you for protecting our community!'),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            child: const Text('Report Post', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
