import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../children/presentation/cubit/children_cubit.dart';
import '../cubit/activities_cubit.dart';

enum _ShapeType {
  circle('Circle', Icons.circle, AppColors.primary600),
  square('Square', Icons.square_rounded, AppColors.secondary600),
  triangle('Triangle', Icons.change_history_rounded, AppColors.terracotta),
  star('Star', Icons.star_rounded, AppColors.amber600),
  diamond('Diamond', Icons.crop_rotate_rounded, AppColors.success600);

  const _ShapeType(this.name, this.icon, this.color);
  final String name;
  final IconData icon;
  final Color color;
}

class ShapeSorterGame extends StatefulWidget {
  const ShapeSorterGame({super.key});

  @override
  State<ShapeSorterGame> createState() => _ShapeSorterGameState();
}

class _ShapeSorterGameState extends State<ShapeSorterGame> {
  late List<_ShapeType> _unplacedShapes;
  final Set<_ShapeType> _placedShapes = {};
  int _mistakes = 0;
  int _secondsElapsed = 0;
  Timer? _timer;
  Timer? _feedbackTimer;

  _ShapeType? _justMatchedShape;
  _ShapeType? _wrongTargetShape;
  String? _feedbackText;
  bool _feedbackPositive = true;
  bool _isCompleted = false;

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
    _mistakes = 0;
    _placedShapes.clear();
    _justMatchedShape = null;
    _wrongTargetShape = null;
    _feedbackText = null;
    _isCompleted = false;
    _unplacedShapes = List.from(_ShapeType.values)..shuffle();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_isCompleted) {
        setState(() => _secondsElapsed++);
      }
    });
  }

  void _showFeedback(String text, {required bool positive}) {
    _feedbackTimer?.cancel();
    setState(() {
      _feedbackText = text;
      _feedbackPositive = positive;
    });
    _feedbackTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() {
          _feedbackText = null;
          _justMatchedShape = null;
          _wrongTargetShape = null;
        });
      }
    });
  }

  void _onShapePlaced(_ShapeType shape, _ShapeType target) {
    if (_isCompleted || _placedShapes.contains(target)) return;

    if (shape == target) {
      HapticFeedback.lightImpact();
      setState(() {
        _placedShapes.add(shape);
        _unplacedShapes.remove(shape);
        _justMatchedShape = shape;
        _wrongTargetShape = null;
      });
      _showFeedback('Awesome! ${shape.name} matched!', positive: true);

      if (_placedShapes.length == _ShapeType.values.length) {
        _isCompleted = true;
        _timer?.cancel();
        // Defer completion dialog until after Draggable finishes cleaning up its OverlayEntry
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Future.delayed(const Duration(milliseconds: 450), () {
            if (mounted) _onGameComplete();
          });
        });
      }
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _mistakes++;
        _wrongTargetShape = target;
        _justMatchedShape = null;
      });
      _showFeedback('Almost! Match the ${shape.name} with its own outline.', positive: false);
    }
  }

  void _onGameComplete() {
    _timer?.cancel();
    final accuracyFactor = (5.0 / (5 + _mistakes)).clamp(0.0, 1.0);
    final speedFactor = (30.0 / (_secondsElapsed > 0 ? _secondsElapsed : 1)).clamp(0.0, 1.0);
    final finalScore = ((accuracyFactor * 0.75 + speedFactor * 0.25) * 100).round().clamp(45, 100);

    String childName = 'Child';
    try {
      final activeChild = context.read<ChildrenCubit>().state.activeChild;
      if (activeChild != null) {
        childName = activeChild.name;
        context.read<ActivitiesCubit>().recordGameCompletion(
              childId: activeChild.id,
              gameTitle: 'Shape Sorter & Outline Match',
              score: finalScore,
              description: 'Successfully sorted 5 shapes with $_mistakes errors in $_secondsElapsed sec.',
            );
      }
    } catch (_) {
      // Safeguard so completion dialog always shows even if a cubit is unavailable
    }

    _showCompletionDialog(finalScore, childName);
  }

  void _showCompletionDialog(int score, String childName) {
    final stars = score >= 85 ? 3 : (score >= 65 ? 2 : 1);
    final headline = stars == 3
        ? 'Amazing Job!'
        : (stars == 2 ? 'Great Sorting!' : 'Well Done!');

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
          icon: Column(
            children: [
              Row(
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
            ],
          ),
          title: Text(headline, textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$childName accurately placed all 5 geometric shapes in ${_secondsElapsed}s with $_mistakes ${_mistakes == 1 ? 'mistake' : 'mistakes'}!',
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
                  'Score: $score% (Fine Motor & Spatial)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primary800,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'This activity builds spatial recognition and hand-eye coordination.',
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
        title: const Text('Shape Sorter'),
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
            // Top Bar
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    'Time: ${_secondsElapsed}s',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Mistakes: $_mistakes',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: _mistakes > 0 ? AppColors.error600 : AppColors.neutral700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Placed: ${_placedShapes.length}/5',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.primary700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // Animated Feedback Banner
            SizedBox(
              height: 44,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _feedbackText != null
                    ? Container(
                        key: ValueKey(_feedbackText),
                        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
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
                                  : Icons.error_outline_rounded,
                              size: 18,
                              color: _feedbackPositive ? AppColors.success : AppColors.error,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _feedbackText!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _feedbackPositive
                                      ? AppColors.success
                                      : AppColors.error,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Center(
                        key: const ValueKey('prompt'),
                        child: Text(
                          'Drag each shape into its matching target outline:',
                          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.neutral700),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Drop Target Outlines
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                alignment: WrapAlignment.center,
                children: _ShapeType.values.map((shape) {
                  final isPlaced = _placedShapes.contains(shape);
                  final isJustMatched = _justMatchedShape == shape;
                  final isWrongTarget = _wrongTargetShape == shape;

                  return DragTarget<_ShapeType>(
                    onWillAcceptWithDetails: (details) => !isPlaced,
                    onAcceptWithDetails: (details) => _onShapePlaced(details.data, shape),
                    builder: (context, candidateData, rejectedData) {
                      final isHovered = candidateData.isNotEmpty && !isPlaced;
                      return AnimatedScale(
                        scale: isJustMatched ? 1.15 : (isHovered ? 1.06 : 1.0),
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: isWrongTarget
                                ? AppColors.errorContainer
                                : (isPlaced
                                    ? shape.color.withValues(alpha: 0.16)
                                    : (isHovered
                                        ? AppColors.primary100
                                        : AppColors.neutral100)),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: isWrongTarget
                                  ? AppColors.error
                                  : (isPlaced
                                      ? shape.color
                                      : (isHovered
                                          ? AppColors.primary600
                                          : AppColors.neutral300)),
                              width: isWrongTarget || isJustMatched ? 3 : 2,
                              strokeAlign: BorderSide.strokeAlignInside,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                shape.icon,
                                size: 44,
                                color: isPlaced
                                    ? shape.color
                                    : AppColors.neutral400.withValues(alpha: 0.6),
                              ),
                              if (isPlaced)
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: AppColors.success,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
            ),

            const Spacer(),

            // Source Draggable Shapes Shelf
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Available Shapes',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    height: 80,
                    child: _unplacedShapes.isEmpty
                        ? const Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.celebration_rounded, color: AppColors.success600),
                                SizedBox(width: 8),
                                Text(
                                  'All shapes placed! Great job!',
                                  style: TextStyle(
                                    color: AppColors.success600,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: _unplacedShapes.map((shape) {
                                return Padding(
                                  key: ValueKey(shape),
                                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                                  child: Draggable<_ShapeType>(
                                    data: shape,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Icon(shape.icon, size: 56, color: shape.color),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.25,
                                      child: Container(
                                        padding: const EdgeInsets.all(AppSpacing.sm),
                                        decoration: BoxDecoration(
                                          color: shape.color.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(AppRadius.md),
                                        ),
                                        child: Icon(shape.icon, size: 44, color: shape.color),
                                      ),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(AppSpacing.sm),
                                      decoration: BoxDecoration(
                                        color: shape.color.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(AppRadius.md),
                                      ),
                                      child: Icon(shape.icon, size: 44, color: shape.color),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
