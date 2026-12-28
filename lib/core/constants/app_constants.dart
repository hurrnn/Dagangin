import 'package:flutter/material.dart';

const List<int> quickCashAmounts = [
  500,
  1000,
  2000,
  5000,
  10000,
  20000,
  50000,
  100000,
];

abstract final class AppColors {
  static const accent = Color(0xFFEA580C);
  static const accentContainer = Color(0xFFFFF7ED);
  static const onAccentContainer = Color(0xFF9A3412);
  static const primary = Color(0xFFC2410C);
  static const onPrimary = Color(0xFFFFFFFF);
  static const surface = Color(0xFFF8F9FA);
  static const surfaceCard = Color(0xFFFFFFFF);
  static const surfaceContainer = Color(0xFFF1F5F9);
  static const surfaceContainerHigh = Color(0xFFE2E8F0);
  static const onSurface = Color(0xFF0F172A);
  static const onSurfaceVariant = Color(0xFF475569);
  static const outline = Color(0xFF94A3B8);
  static const outlineVariant = Color(0xFFE2E8F0);
  static const success = Color(0xFF047857);
  static const onSuccess = Color(0xFFFFFFFF);
  static const successContainer = Color(0xFFECFDF5);
  static const onSuccessContainer = Color(0xFF065F46);
  static const error = Color(0xFFDC2626);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFEF2F2);
  static const onErrorContainer = Color(0xFF991B1B);
}
