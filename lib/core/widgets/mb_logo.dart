import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class MbLogo extends StatelessWidget {
  const MbLogo({super.key, this.size = 72, this.showWordmark = false});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.tertiary],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Icon(
        Icons.local_florist_rounded,
        color: Colors.white,
        size: size * 0.55,
      ),
    );
    if (!showWordmark) return Semantics(label: 'MindBloom', child: mark);
    return Semantics(
      label: 'MindBloom',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          SizedBox(height: size * 0.22),
          Text.rich(
            TextSpan(
              children: const [
                TextSpan(
                  text: 'Mind',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
                TextSpan(
                  text: 'Bloom',
                  style: TextStyle(color: AppColors.primary),
                ),
              ],
              style: AppTypography.display.copyWith(fontSize: size * 0.42),
            ),
          ),
        ],
      ),
    );
  }
}
