import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/presentation/cubit/children_cubit.dart';
import '../cubit/activities_cubit.dart';

class _Question {
  const _Question({
    required this.id,
    required this.title,
    required this.description,
  });

  final String id;
  final String title;
  final String description;
}

const _kQuestions = [
  _Question(
    id: 'q1',
    title: 'Joint Attention & Eye Contact',
    description: 'Does your child look directly into your eyes when spoken to or when smiling back at you?',
  ),
  _Question(
    id: 'q2',
    title: 'Response to Name',
    description: 'Does your child turn their head and respond when you call their name from across the room without visual cues?',
  ),
  _Question(
    id: 'q3',
    title: 'Pointing to Show Interest',
    description: 'Does your child point with their index finger to show you an interesting object or toy?',
  ),
  _Question(
    id: 'q4',
    title: 'Imitation & Pretend Play',
    description: 'Does your child imitate everyday actions like drinking from a toy cup or talking on a pretend phone?',
  ),
  _Question(
    id: 'q5',
    title: 'Expressive Communication',
    description: 'Does your child use gestures or words/sounds to indicate when they want something or need help?',
  ),
];

class DevelopmentalQuestionnaireScreen extends StatefulWidget {
  const DevelopmentalQuestionnaireScreen({super.key});

  @override
  State<DevelopmentalQuestionnaireScreen> createState() =>
      _DevelopmentalQuestionnaireScreenState();
}

class _DevelopmentalQuestionnaireScreenState
    extends State<DevelopmentalQuestionnaireScreen> {
  final Map<String, int> _answers = {}; // questionId -> 0 (Not Yet), 1 (Sometimes), 2 (Consistently)
  bool _submitted = false;
  int _calculatedScore = 0;

  void _submit(Child? activeChild) {
    if (_answers.length < _kQuestions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please answer all 5 questions before submitting.')),
      );
      return;
    }

    final totalPoints = _answers.values.fold(0, (sum, val) => sum + val);
    final maxPoints = _kQuestions.length * 2;
    final score = ((totalPoints / maxPoints) * 100).round();

    setState(() {
      _calculatedScore = score;
      _submitted = true;
    });

    if (activeChild != null) {
      final triage = _getTriage(score);
      context.read<ActivitiesCubit>().recordGameCompletion(
            childId: activeChild.id,
            gameTitle: 'Developmental Milestones Screen (5-Q)',
            score: score,
            description: 'Triage: ${triage.bandName}. $totalPoints/$maxPoints points earned.',
          );
    }
  }

  _TriageResult _getTriage(int score) {
    if (score >= 70) {
      return const _TriageResult(
        bandName: 'On Track',
        color: AppColors.success600,
        backgroundColor: AppColors.success50,
        icon: Icons.check_circle_outline_rounded,
        summary: 'Your child is demonstrating key social-communication and engagement behaviors expected for their age band.',
        recommendation: 'Continue supporting daily interactions, playful imitation, and shared reading time.',
      );
    } else if (score >= 40) {
      return const _TriageResult(
        bandName: 'Monitor & Guided Practice',
        color: AppColors.amber700,
        backgroundColor: AppColors.amber50,
        icon: Icons.info_outline_rounded,
        summary: 'Your child is developing emerging communication behaviors but could benefit from targeted joint-attention exercises.',
        recommendation: 'Try our curated communication play activities. If no change in 4 weeks, consider a speech-language consultation.',
      );
    } else {
      return const _TriageResult(
        bandName: 'Specialist Consultation Recommended',
        color: AppColors.terracotta,
        backgroundColor: AppColors.primary50,
        icon: Icons.healing_outlined,
        summary: 'Several key developmental milestones were reported as not yet emerging.',
        recommendation: 'We recommend scheduling a clinical developmental assessment with a pediatric specialist for proactive support.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeChild = context.watch<ChildrenCubit>().state.activeChild;
    final theme = Theme.of(context);

    if (_submitted) {
      final triage = _getTriage(_calculatedScore);

      return Scaffold(
        appBar: AppBar(title: const Text('Assessment Results')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: triage.backgroundColor,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: triage.color.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Icon(triage.icon, size: 56, color: triage.color),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      triage.bandName,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: triage.color,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Developmental Score: $_calculatedScore%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.neutral800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              MbCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Clinical Summary',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      triage.summary,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Recommended Next Steps',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      triage.recommendation,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.4,
                        color: AppColors.neutral700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              MbButton.primary(
                label: 'Return to Activities Hub',
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/activities');
                  }
                },
              ),
              const SizedBox(height: AppSpacing.md),
              MbButton.secondary(
                label: 'View in Progress Timeline',
                onPressed: () {
                  if (activeChild != null) {
                    context.push('/children/${activeChild.id}/progress');
                  }
                },
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Developmental Questionnaire'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MbCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.primary600, size: 24),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'For ${activeChild?.name ?? 'your child'}: Answer based on behavior observed consistently over the last 30 days.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.neutral700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            ..._kQuestions.asMap().entries.map((entry) {
              final idx = entry.key + 1;
              final q = entry.value;
              final currentVal = _answers[q.id];

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: MbCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$idx. ${q.title}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        q.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.neutral600,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 0, label: Text('Not Yet')),
                          ButtonSegment(value: 1, label: Text('Sometimes')),
                          ButtonSegment(value: 2, label: Text('Consistently')),
                        ],
                        selected: currentVal != null ? {currentVal} : {},
                        onSelectionChanged: (set) {
                          setState(() => _answers[q.id] = set.first);
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: AppSpacing.md),
            MbButton.primary(
              label: 'Submit Assessment',
              onPressed: () => _submit(activeChild),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

class _TriageResult {
  const _TriageResult({
    required this.bandName,
    required this.color,
    required this.backgroundColor,
    required this.icon,
    required this.summary,
    required this.recommendation,
  });

  final String bandName;
  final Color color;
  final Color backgroundColor;
  final IconData icon;
  final String summary;
  final String recommendation;
}
