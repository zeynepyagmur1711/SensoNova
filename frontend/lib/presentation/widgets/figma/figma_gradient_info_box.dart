import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Figma-style gradient info box (used for insight/summary cards).
class FigmaGradientInfoBox extends StatelessWidget {
  const FigmaGradientInfoBox({
    super.key,
    required this.child,
    this.colors = const [AppColors.gradientEnd, AppColors.gradientStart],
  });

  final Widget child;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors.map((c) => c.withValues(alpha: 0.1)).toList(),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.first.withValues(alpha: 0.2),
        ),
      ),
      child: child,
    );
  }
}
