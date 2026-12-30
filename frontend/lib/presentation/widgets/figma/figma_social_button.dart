import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

enum FigmaSocialButtonType { google, apple }

/// Figma-style social login button with outlined card style.
class FigmaSocialButton extends StatelessWidget {
  const FigmaSocialButton({
    super.key,
    required this.type,
    required this.onPressed,
    this.label,
    this.height = 52,
    this.borderRadius = 16,
  });

  final FigmaSocialButtonType type;
  final VoidCallback? onPressed;
  final String? label;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.cardBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildIcon(),
            const SizedBox(width: 10),
            Text(
              label ?? (type == FigmaSocialButtonType.google ? 'Google' : 'Apple'),
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    if (type == FigmaSocialButtonType.google) {
      return _GoogleIcon(size: 20);
    }
    return Icon(
      Icons.apple,
      size: 22,
      color: AppColors.textPrimary,
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    // Official Google "G" multi-color logo.
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoogleIconPainter(),
      ),
    );
  }
}

class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;

    path.moveTo(w * 0.94, h * 0.51);
    path.cubicTo(w * 0.94, h * 0.48, w * 0.93, h * 0.44, w * 0.92, h * 0.41);
    path.lineTo(w * 0.50, h * 0.41);
    path.lineTo(w * 0.50, h * 0.59);
    path.lineTo(w * 0.75, h * 0.59);
    path.cubicTo(w * 0.74, h * 0.65, w * 0.70, h * 0.70, w * 0.64, h * 0.73);
    path.lineTo(w * 0.79, h * 0.85);
    path.cubicTo(w * 0.88, h * 0.76, w * 0.94, h * 0.64, w * 0.94, h * 0.51);
    path.close();

    final paint = Paint()..color = const Color(0xFF4285F4);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
