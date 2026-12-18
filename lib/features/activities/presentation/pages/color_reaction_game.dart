import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../children/presentation/cubit/children_cubit.dart';
import '../cubit/activities_cubit.dart';

class _GameColor {
  const _GameColor({required this.name, required this.color});
  final String name;
  final Color color;
}

const _kGameColors = [
  _GameColor(name: 'RED', color: Color(0xFFE53935)),
  _GameColor(name: 'GREEN', color: Color(0xFF43A047)),
  _GameColor(name: 'BLUE', color: Color(0xFF1E88E5)),
  _GameColor(name: 'YELLOW', color: Color(0xFFFDD835)),
];

enum _RoundFeedback { none, correct, wrong, timeout }

class ColorReactionGame extends StatefulWidget {
  const ColorReactionGame({super.key});

  @override
  State<ColorReactionGame> createState() => _ColorReactionGameState();
}

class _ColorReactionGameState extends State<ColorReactionGame> {
  final Random _rnd = Random();
  int _currentRound = 0;
  static const int _totalRounds = 5;

  late _GameColor _targetColor;
  late List<_GameColor> _shuffledColors;

  int _correctHits = 0;
  int _reactionTotalMs = 0;
  DateTime? _roundStartTime;
  Timer? _roundTimer;
  Timer? _transitionTimer;
  double _roundProgress = 1.0;

  bool _isTransitioning = false;
  _RoundFeedback _feedback = _RoundFeedback.none;
  String? _tappedColorName;
  String? _feedbackSubtext;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  @override
  void dispose() {
    _roundTimer?.cancel();
    _transitionTimer?.cancel();
    super.dispose();
  }

  void _startNewGame() {
    _roundTimer?.cancel();
    _transitionTimer?.cancel();
    _currentRound = 0;
    _correctHits = 0;
    _reactionTotalMs = 0;
    _isTransitioning = false;
    _feedback = _RoundFeedback.none;
    _tappedColorName = null;
    _feedbackSubtext = null;
    _nextRound();
  }

  void _nextRound() {
    _roundTimer?.cancel();
    if (_currentRound >= _totalRounds) {
      _onGameComplete();
      return;
    }

    _currentRound++;
    _targetColor = _kGameColors[_rnd.nextInt(_kGameColors.length)];
    _shuffledColors = List.from(_kGameColors)..shuffle();
    _roundStartTime = DateTime.now();
    _roundProgress = 1.0;
    _isTransitioning = false;
    _feedback = _RoundFeedback.none;
    _tappedColorName = null;
    _feedbackSubtext = null;

    const roundDurationMs = 3000;
    final startMs = DateTime.now().millisecondsSinceEpoch;

    _roundTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final elapsed = DateTime.now().millisecondsSinceEpoch - startMs;
      final remaining = (roundDurationMs - elapsed) / roundDurationMs;
      if (remaining <= 0) {
        timer.cancel();
        _onColorTapped(null); // Time out
      } else {
        setState(() => _roundProgress = remaining);
      }
    });

    if (mounted) setState(() {});
  }

  void _onColorTapped(_GameColor? tapped) {
    if (_isTransitioning) return;

    _roundTimer?.cancel();
    _isTransitioning = true;

    final now = DateTime.now();
    final reactionMs = _roundStartTime != null
        ? now.difference(_roundStartTime!).inMilliseconds
        : 3000;

    _reactionTotalMs += reactionMs;

    if (tapped == null) {
      HapticFeedback.mediumImpact();
      setState(() {
        _feedback = _RoundFeedback.timeout;
        _tappedColorName = null;
        _feedbackSubtext = "Time's up!";
      });
    } else if (tapped.name == _targetColor.name) {
      HapticFeedback.lightImpact();
      setState(() {
        _correctHits++;
        _feedback = _RoundFeedback.correct;
        _tappedColorName = tapped.name;
        _feedbackSubtext = 'Awesome! ${reactionMs}ms';
      });
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _feedback = _RoundFeedback.wrong;
        _tappedColorName = tapped.name;
        _feedbackSubtext = 'Oops! That was ${tapped.name}';
      });
    }

    _transitionTimer?.cancel();
    _transitionTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) _nextRound();
    });
  }

  void _onGameComplete() {
    _roundTimer?.cancel();
    final avgReactionMs = _reactionTotalMs ~/ _totalRounds;
    final hitRatio = _correctHits / _totalRounds;
    final speedRatio = ((2000 - avgReactionMs) / 1200).clamp(0.2, 1.0);
    final finalScore = ((hitRatio * 0.75 + speedRatio * 0.25) * 100).round().clamp(30, 100);

    String childName = 'Child';
    try {
      final activeChild = context.read<ChildrenCubit>().state.activeChild;
      if (activeChild != null) {
        childName = activeChild.name;
        context.read<ActivitiesCubit>().recordGameCompletion(
              childId: activeChild.id,
              gameTitle: 'Color Reaction Tap',
              score: finalScore,
              description: 'Scored $_correctHits/$_totalRounds correct with ${avgReactionMs}ms average reaction speed.',
            );
      }
    } catch (_) {
      // Ensure dialog always opens
    }

    _showCompletionDialog(finalScore, avgReactionMs, childName);
  }

  void _showCompletionDialog(int score, int avgMs, String childName) {
    final stars = _correctHits >= 4 ? 3 : (_correctHits >= 2 ? 2 : 1);
    final title = _correctHits >= 4
        ? 'Super Reflexes!'
        : (_correctHits >= 2 ? 'Great Effort!' : 'Keep Practicing!');

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
          icon: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final earned = i < stars;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  earned ? Icons.star_rounded : Icons.star_border_rounded,
                  color: earned ? AppColors.amber600 : AppColors.neutral300,
                  size: i == 1 ? 48 : 36,
                ),
              );
            }),
          ),
          title: Text(title, textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$childName hit $_correctHits of $_totalRounds colors with an average reaction time of ${avgMs}ms!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.primary100,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  'Score: $score% (Inhibition & Processing)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primary800,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'This game evaluates impulse control, focus, and rapid sensory processing.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.neutral600),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                setState(() => _startNewGame());
              },
              child: const Text('Play Again'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                if (context.canPop()) context.pop();
              },
              child: const Text('Back to Hub'),
            ),
          ],
        );
      },
    );
  }

  Color _promptBorderColor() {
    switch (_feedback) {
      case _RoundFeedback.correct:
        return AppColors.success;
      case _RoundFeedback.wrong:
        return AppColors.error;
      case _RoundFeedback.timeout:
        return AppColors.warning;
      case _RoundFeedback.none:
        return AppColors.neutral200;
    }
  }

  Color _promptBgColor() {
    switch (_feedback) {
      case _RoundFeedback.correct:
        return AppColors.successContainer;
      case _RoundFeedback.wrong:
        return AppColors.errorContainer;
      case _RoundFeedback.timeout:
        return AppColors.warningContainer;
      case _RoundFeedback.none:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Color Reaction Tap'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Restart',
            onPressed: () => setState(() => _startNewGame()),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              // Round progress indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Round $_currentRound of $_totalRounds',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Hits: $_correctHits',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.primary700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              LinearProgressIndicator(
                value: _roundProgress,
                backgroundColor: AppColors.neutral200,
                valueColor: AlwaysStoppedAnimation(
                  _roundProgress > 0.3 ? AppColors.primary600 : AppColors.error500,
                ),
                minHeight: 8,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // Target Prompt Card with animated right/wrong feedback
              AnimatedScale(
                scale: _feedback == _RoundFeedback.correct ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl, horizontal: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: _promptBgColor(),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: _promptBorderColor(),
                      width: _feedback == _RoundFeedback.none ? 1 : 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      if (_feedback == _RoundFeedback.none) ...[
                        Text(
                          'TAP THE COLOR:',
                          style: theme.textTheme.labelMedium?.copyWith(
                            letterSpacing: 1.5,
                            color: AppColors.neutral600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _targetColor.name,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: _targetColor.color,
                            letterSpacing: 2.0,
                          ),
                        ),
                      ] else ...[
                        Icon(
                          _feedback == _RoundFeedback.correct
                              ? Icons.check_circle_rounded
                              : (_feedback == _RoundFeedback.timeout
                                  ? Icons.timer_off_rounded
                                  : Icons.cancel_rounded),
                          size: 40,
                          color: _feedback == _RoundFeedback.correct
                              ? AppColors.success
                              : (_feedback == _RoundFeedback.timeout
                                  ? AppColors.warning
                                  : AppColors.error),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _feedbackSubtext ?? '',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _feedback == _RoundFeedback.correct
                                ? AppColors.success
                                : (_feedback == _RoundFeedback.timeout
                                    ? AppColors.warning
                                    : AppColors.error),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // 2x2 Color Buttons
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.3,
                ),
                itemCount: _shuffledColors.length,
                itemBuilder: (context, index) {
                  final colorItem = _shuffledColors[index];
                  final isTapped = _tappedColorName == colorItem.name;
                  final isCorrectButton =
                      _isTransitioning && isTapped && _feedback == _RoundFeedback.correct;
                  final isWrongButton =
                      _isTransitioning && isTapped && _feedback == _RoundFeedback.wrong;

                  return AnimatedScale(
                    scale: isCorrectButton ? 1.06 : (isWrongButton ? 0.94 : 1.0),
                    duration: const Duration(milliseconds: 180),
                    child: Material(
                      color: colorItem.color,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      elevation: isCorrectButton ? 6 : 3,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        onTap: _isTransitioning ? null : () => _onColorTapped(colorItem),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: isCorrectButton
                                ? Border.all(color: Colors.white, width: 4)
                                : (isWrongButton
                                    ? Border.all(color: Colors.black54, width: 3)
                                    : null),
                          ),
                          child: Center(
                            child: isCorrectButton
                                ? const Icon(Icons.check_rounded, color: Colors.white, size: 48)
                                : isWrongButton
                                    ? const Icon(Icons.close_rounded, color: Colors.white, size: 48)
                                    : Text(
                                        colorItem.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black38,
                                              blurRadius: 4,
                                              offset: Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                      ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
