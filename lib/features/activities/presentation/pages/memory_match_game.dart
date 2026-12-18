import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../children/presentation/cubit/children_cubit.dart';
import '../cubit/activities_cubit.dart';

class _CardModel {
  _CardModel({required this.id, required this.icon, required this.color});
  final int id;
  final IconData icon;
  final Color color;
  bool isFlipped = false;
  bool isMatched = false;
}

class MemoryMatchGame extends StatefulWidget {
  const MemoryMatchGame({super.key});

  @override
  State<MemoryMatchGame> createState() => _MemoryMatchGameState();
}

class _MemoryMatchGameState extends State<MemoryMatchGame> {
  late List<_CardModel> _cards;
  int _firstFlippedIndex = -1;
  int _secondFlippedIndex = -1;
  bool _isProcessing = false;
  int _moves = 0;
  int _matchedPairs = 0;
  int _secondsElapsed = 0;
  Timer? _timer;
  Timer? _feedbackTimer;

  Set<int> _justMatchedIndices = {};
  Set<int> _mismatchIndices = {};
  String? _feedbackText;
  bool _feedbackPositive = true;

  final List<IconData> _icons = const [
    Icons.wb_sunny_rounded,
    Icons.star_rounded,
    Icons.pets_rounded,
    Icons.favorite_rounded,
    Icons.local_florist_rounded,
    Icons.music_note_rounded,
  ];

  final List<Color> _colors = const [
    AppColors.amber600,
    AppColors.secondary500,
    AppColors.primary600,
    AppColors.terracotta,
    AppColors.success500,
    AppColors.primary700,
  ];

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _feedbackTimer?.cancel();
    super.dispose();
  }

  void _startNewGame() {
    _timer?.cancel();
    _feedbackTimer?.cancel();
    _secondsElapsed = 0;
    _moves = 0;
    _matchedPairs = 0;
    _firstFlippedIndex = -1;
    _secondFlippedIndex = -1;
    _isProcessing = false;
    _justMatchedIndices = {};
    _mismatchIndices = {};
    _feedbackText = null;

    // Generate 6 pairs (12 cards)
    final items = <_CardModel>[];
    for (int i = 0; i < 6; i++) {
      items.add(_CardModel(id: i, icon: _icons[i], color: _colors[i]));
      items.add(_CardModel(id: i, icon: _icons[i], color: _colors[i]));
    }
    items.shuffle();
    _cards = items;

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _secondsElapsed++);
    });
  }

  void _showFeedback(String text, {required bool positive}) {
    _feedbackTimer?.cancel();
    setState(() {
      _feedbackText = text;
      _feedbackPositive = positive;
    });
    _feedbackTimer = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _feedbackText = null;
          _justMatchedIndices = {};
        });
      }
    });
  }

  void _onCardTap(int index) {
    if (_isProcessing || _cards[index].isFlipped || _cards[index].isMatched) return;

    HapticFeedback.selectionClick();
    setState(() {
      _cards[index].isFlipped = true;
    });

    if (_firstFlippedIndex == -1) {
      _firstFlippedIndex = index;
    } else {
      _secondFlippedIndex = index;
      _moves++;
      _isProcessing = true;

      if (_cards[_firstFlippedIndex].id == _cards[_secondFlippedIndex].id) {
        // Match!
        HapticFeedback.lightImpact();
        final matchedA = _firstFlippedIndex;
        final matchedB = _secondFlippedIndex;
        setState(() {
          _cards[matchedA].isMatched = true;
          _cards[matchedB].isMatched = true;
          _matchedPairs++;
          _justMatchedIndices = {matchedA, matchedB};
          _mismatchIndices = {};
          _firstFlippedIndex = -1;
          _secondFlippedIndex = -1;
          _isProcessing = false;
        });
        _showFeedback('Great match! ($_matchedPairs/6)', positive: true);

        if (_matchedPairs == 6) {
          _timer?.cancel();
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) _onGameComplete();
          });
        }
      } else {
        // No match, highlight red briefly then flip back
        HapticFeedback.mediumImpact();
        setState(() {
          _mismatchIndices = {_firstFlippedIndex, _secondFlippedIndex};
        });
        _showFeedback('Not a match — try again!', positive: false);

        Timer(const Duration(milliseconds: 850), () {
          if (mounted) {
            setState(() {
              _cards[_firstFlippedIndex].isFlipped = false;
              _cards[_secondFlippedIndex].isFlipped = false;
              _mismatchIndices = {};
              _firstFlippedIndex = -1;
              _secondFlippedIndex = -1;
              _isProcessing = false;
            });
          }
        });
      }
    }
  }

  void _onGameComplete() {
    _timer?.cancel();
    final efficiency = (6.0 / _moves).clamp(0.0, 1.0);
    final timeScore = (60.0 / (_secondsElapsed > 0 ? _secondsElapsed : 1)).clamp(0.0, 1.0);
    final finalScore = ((efficiency * 0.7 + timeScore * 0.3) * 100).round().clamp(40, 100);

    String childName = 'Child';
    try {
      final activeChild = context.read<ChildrenCubit>().state.activeChild;
      if (activeChild != null) {
        childName = activeChild.name;
        context.read<ActivitiesCubit>().recordGameCompletion(
              childId: activeChild.id,
              gameTitle: 'Memory Match Card Game',
              score: finalScore,
              description: 'Matched 6 pairs in $_moves moves and $_secondsElapsed seconds.',
            );
      }
    } catch (_) {
      // Ensure dialog always opens
    }

    _showCompletionDialog(finalScore, childName);
  }

  void _showCompletionDialog(int score, String childName) {
    final stars = score >= 85 ? 3 : (score >= 65 ? 2 : 1);
    final title = stars == 3
        ? 'Brilliant Memory!'
        : (stars == 2 ? 'Great Job!' : 'Pairs Completed!');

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
                'Memory Match Completed',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '$childName completed 6 pairs in $_moves moves (${_secondsElapsed}s)!',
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
                  'Score: $score% (Working Memory)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primary800,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'This result has been automatically saved to your child\'s developmental progress timeline.',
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory Match'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Restart',
            onPressed: () => setState(() => _startNewGame()),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Stats bar
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatChip(
                    icon: Icons.timer_outlined,
                    label: '${_secondsElapsed}s',
                  ),
                  _StatChip(
                    icon: Icons.touch_app_outlined,
                    label: '$_moves moves',
                  ),
                  _StatChip(
                    icon: Icons.check_circle_outline,
                    label: '$_matchedPairs/6 matched',
                  ),
                ],
              ),
            ),

            // Animated feedback banner
            SizedBox(
              height: 40,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _feedbackText != null
                    ? Container(
                        key: ValueKey(_feedbackText),
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
                        decoration: BoxDecoration(
                          color: _feedbackPositive
                              ? AppColors.successContainer
                              : AppColors.errorContainer,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(
                            color: _feedbackPositive ? AppColors.success : AppColors.error,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _feedbackPositive
                                  ? Icons.check_circle_rounded
                                  : Icons.close_rounded,
                              size: 16,
                              color: _feedbackPositive ? AppColors.success : AppColors.error,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _feedbackText!,
                              style: TextStyle(
                                color: _feedbackPositive ? AppColors.success : AppColors.error,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Center(
                        key: const ValueKey('hint'),
                        child: Text(
                          'Tap two cards to find matching pairs.',
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.neutral600),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Card Grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisSpacing: AppSpacing.sm,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: _cards.length,
                  itemBuilder: (context, index) {
                    final card = _cards[index];
                    final showFront = card.isFlipped || card.isMatched;
                    final isJustMatched = _justMatchedIndices.contains(index);
                    final isMismatch = _mismatchIndices.contains(index);

                    return GestureDetector(
                      onTap: () => _onCardTap(index),
                      child: AnimatedScale(
                        scale: isJustMatched ? 1.08 : (isMismatch ? 0.94 : 1.0),
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          decoration: BoxDecoration(
                            color: isMismatch
                                ? AppColors.errorContainer
                                : (card.isMatched
                                    ? AppColors.successContainer
                                    : (showFront ? Colors.white : AppColors.primary600)),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: isMismatch
                                  ? AppColors.error
                                  : (card.isMatched
                                      ? AppColors.success
                                      : (showFront ? AppColors.neutral300 : AppColors.primary700)),
                              width: isMismatch || isJustMatched ? 3 : 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              showFront
                                  ? Icon(card.icon, color: card.color, size: 40)
                                  : const Icon(Icons.star_border_rounded, color: Colors.white, size: 32),
                              if (card.isMatched)
                                const Positioned(
                                  top: 6,
                                  right: 6,
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.success,
                                    size: 18,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.neutral100,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.neutral700),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
