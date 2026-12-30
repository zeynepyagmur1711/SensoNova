import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Figma-style full-width pill filter buttons.
class FigmaPillFilter<T> extends StatelessWidget {
  const FigmaPillFilter({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: options.map((item) {
          final (value, label) = item;
          final isSelected = selected == value;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: value == options.last.$1 ? 0 : 8,
              ),
              child: Material(
                color: isSelected ? AppColors.regulated : AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  onTap: () => onSelected(value),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.regulated
                            : AppColors.cardBorder,
                      ),
                    ),
                    child: Text(
                      label,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
