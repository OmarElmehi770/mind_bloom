import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/mb_card.dart';
import '../cubit/activities_cubit.dart';
import '../../domain/entities/activity_entities.dart';

class ArticleDetailScreen extends StatefulWidget {
  const ArticleDetailScreen({super.key, required this.articleId});

  final String articleId;

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool _isPlaying = false;
  double _playbackPosition = 0.35; // 35% elapsed

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<ActivitiesCubit, ActivitiesState>(
      builder: (context, state) {
        final article = state.articles.cast<ExploreArticle?>().firstWhere(
              (a) => a?.id == widget.articleId,
              orElse: () => null,
            );

        if (article == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Article')),
            body: const Center(child: Text('Article not found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(article.category),
            actions: [
              IconButton(
                icon: Icon(
                  article.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: article.isBookmarked ? AppColors.terracotta : null,
                ),
                tooltip: article.isBookmarked ? 'Bookmarked' : 'Bookmark',
                onPressed: () {
                  context.read<ActivitiesCubit>().toggleBookmark(article.id);
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category & Reading Time
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary100,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Text(
                        article.category,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.primary800,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${article.readTimeMinutes} min ${article.isVideo ? 'watch' : 'read'}',
                      style: theme.textTheme.labelSmall?.copyWith(color: AppColors.neutral600),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.secondary100,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Text(
                        article.targetAgeBand.displayName,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.secondary700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Title
                Text(
                  article.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'By ${article.author}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.neutral500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Mock Video Player UI if isVideo is true
                if (article.isVideo) ...[
                  Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppColors.neutral900,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Background placeholder graphics
                        Icon(
                          Icons.ondemand_video_rounded,
                          size: 80,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),

                        // Center Play/Pause button
                        IconButton(
                          iconSize: 56,
                          icon: Icon(
                            _isPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_filled_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () => setState(() => _isPlaying = !_isPlaying),
                        ),

                        // Bottom Player Controls Bar
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
                            color: Colors.black54,
                            child: Row(
                              children: [
                                Text(
                                  _isPlaying ? '0:48' : '0:00',
                                  style: const TextStyle(color: Colors.white, fontSize: 11),
                                ),
                                Expanded(
                                  child: Slider(
                                    value: _playbackPosition,
                                    activeColor: AppColors.terracotta,
                                    inactiveColor: Colors.white30,
                                    onChanged: (val) => setState(() => _playbackPosition = val),
                                  ),
                                ),
                                Text(
                                  '${article.readTimeMinutes}:00',
                                  style: const TextStyle(color: Colors.white, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // Body Content
                Text(
                  article.content,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.neutral800,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Key Takeaways Box
                MbCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.lightbulb_outline_rounded, color: AppColors.amber600),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'Key Takeaways for Parents',
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _TakeawayItem(text: 'Establish consistent routines with predictable sensory cues.'),
                      _TakeawayItem(text: 'Celebrate small attempts and partial successes enthusiastically.'),
                      _TakeawayItem(text: 'Pause and give your child 5-10 seconds to respond before assisting.'),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TakeawayItem extends StatelessWidget {
  const _TakeawayItem({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: AppColors.primary700, fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.neutral700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
