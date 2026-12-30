import 'package:flutter/material.dart';

abstract final class AppColors {
  // Regulation state colors (Section 13.2 — color-blind compatible)
  static const regulated = Color(0xFF6BB6A0);      // green-teal
  static const mildElevated = Color(0xFFF2A154);   // orange
  static const highActivation = Color(0xFFE05555); // red
  static const supportActive = Color(0xFF9B89C9);  // purple
  static const noDevice = Color(0xFF8A8A8A);       // grey

  // Primary gradient (Figma auth/header accent)
  static const gradientStart = Color(0xFF4A7C9E);  // teal-blue
  static const gradientEnd = Color(0xFF6BB6A0);    // green-teal

  // Background & surface
  static const background = Color(0xFFF8FAFB);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF1F5F9);
  static const cardBorder = Color(0xFFE2E8F0);

  // Text
  static const textPrimary = Color(0xFF1A2332);
  static const textSecondary = Color(0xFF64748B);
  static const textDisabled = Color(0xFFB0BEC5);

  // Semantic
  static const error = Color(0xFFE05555);
  static const warning = Color(0xFFF2A154);
  static const success = Color(0xFF6BB6A0);
  static const info = Color(0xFF60A5FA);

  // BLE status
  static const bleConnected = regulated;
  static const bleDisconnected = noDevice;
  static const bleConnecting = mildElevated;
}
