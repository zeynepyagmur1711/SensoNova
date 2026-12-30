import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Figma-style gradient avatar with optional camera overlay.
class FigmaAvatar extends StatelessWidget {
  const FigmaAvatar({
    super.key,
    this.size = 80,
    this.icon = Icons.person_outline,
    this.showCamera = true,
    this.onCameraTap,
    this.imageUrl,
  });

  final double size;
  final IconData icon;
  final bool showCamera;
  final VoidCallback? onCameraTap;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [AppColors.gradientStart, AppColors.gradientEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: imageUrl != null
              ? ClipOval(
                  child: Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildDefaultIcon(),
                  ),
                )
              : _buildDefaultIcon(),
        ),
        if (showCamera)
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: onCameraTap,
              child: Container(
                width: size * 0.35,
                height: size * 0.35,
                decoration: BoxDecoration(
                  color: AppColors.regulated,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.regulated.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white,
                  size: size * 0.18,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDefaultIcon() {
    return Center(
      child: Icon(
        icon,
        color: Colors.white,
        size: size * 0.45,
      ),
    );
  }
}
