import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class MbAvatar extends StatelessWidget {
  const MbAvatar({
    required this.initial,
    super.key,
    this.photoBytes,
    this.colorIndex = 0,
    this.size = 48,
    this.ringColor,
    this.semanticLabel,
  });

  factory MbAvatar.fromName({
    required String name,
    Key? key,
    Uint8List? photoBytes,
    int colorIndex = 0,
    double radius = 24,
    Color? ringColor,
    String? semanticLabel,
  }) {
    final initial = name.trim().isEmpty
        ? '?'
        : String.fromCharCode(name.trim().runes.first).toUpperCase();
    return MbAvatar(
      key: key,
      initial: initial,
      photoBytes: photoBytes,
      colorIndex: colorIndex,
      size: radius * 2,
      ringColor: ringColor,
      semanticLabel: semanticLabel,
    );
  }

  final String initial;
  final Uint8List? photoBytes;
  final int colorIndex;
  final double size;
  final Color? ringColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final bg =
        AppColors.avatarPalette[colorIndex % AppColors.avatarPalette.length];
    return Semantics(
      label: semanticLabel,
      image: true,
      child: Container(
        width: size,
        height: size,
        padding: ringColor == null ? null : const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: ringColor == null
              ? null
              : Border.all(color: ringColor!, width: 2),
        ),
        child: ClipOval(
          child: photoBytes != null
              ? Image.memory(
                  photoBytes!,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                )
              : ColoredBox(
                  color: bg,
                  child: Center(
                    child: Text(
                      initial,
                      style: AppTypography.h2.copyWith(
                        fontSize: size * 0.42,
                        color: AppColors.textPrimary.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
