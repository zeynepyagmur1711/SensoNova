import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Figma-style custom iOS-like switch.
class FigmaSwitch extends StatelessWidget {
  const FigmaSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.thumbSize = 20,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final double thumbSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged != null ? () => onChanged!(!value) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 28,
        decoration: BoxDecoration(
          color: value ? AppColors.regulated : AppColors.cardBorder,
          borderRadius: BorderRadius.circular(14),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          curve: Curves.easeInOut,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Container(
              width: thumbSize,
              height: thumbSize,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
