import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Figma-style icon container with tinted background.
class FigmaIconContainer extends StatelessWidget {
  const FigmaIconContainer({
    super.key,
    required this.icon,
    this.size = 44,
    this.iconSize = 22,
    this.color,
    this.borderRadius = 12,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color? color;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? AppColors.regulated;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: iconColor,
      ),
    );
  }
}
