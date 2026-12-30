import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';

/// Figma-style full-width outlined secondary button.
class FigmaOutlinedButton extends StatelessWidget {
  const FigmaOutlinedButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.foregroundColor,
    this.borderColor,
    this.height = 56,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? foregroundColor;
  final Color? borderColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fg = foregroundColor ?? AppColors.gradientStart;
    final border = borderColor ?? AppColors.cardBorder;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.md),
          ),
          textStyle: AppTextStyles.labelLarge,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 10),
            ],
            Text(label),
          ],
        ),
      ),
    );
  }
}
