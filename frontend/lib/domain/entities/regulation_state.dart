import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum RegulationState {
  stable,
  mildDysregulation,
  highRisk,
  interventionActive,
  noDevice;

  Color get color => switch (this) {
        RegulationState.stable => AppColors.regulated,
        RegulationState.mildDysregulation => AppColors.mildElevated,
        RegulationState.highRisk => AppColors.highActivation,
        RegulationState.interventionActive => AppColors.supportActive,
        RegulationState.noDevice => AppColors.noDevice,
      };

  IconData get icon => switch (this) {
        RegulationState.stable => Icons.check_circle_outline,
        RegulationState.mildDysregulation => Icons.warning_amber_outlined,
        RegulationState.highRisk => Icons.error_outline,
        RegulationState.interventionActive => Icons.bolt_outlined,
        RegulationState.noDevice => Icons.bluetooth_disabled,
      };
}

enum UserRole { patient, caregiver, therapist }

enum SensorStatus { optimal, elevated, low }

enum VibrationMode { off, continuous, pulse }
