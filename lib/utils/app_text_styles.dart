import 'package:flutter/material.dart';
import 'app_colors.dart';

// Text styles that are used again and again.
// The font (Plus Jakarta Sans) comes from the theme in app_theme.dart.
class AppTextStyles {
  static const TextStyle bigTitle = TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textDark);
  static const TextStyle title = TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark);
  static const TextStyle sectionTitle = TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textDark);
  static const TextStyle subtitle = TextStyle(fontSize: 13, color: AppColors.textGrey, height: 1.45);
  static const TextStyle label = TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textDark);
  static const TextStyle small = TextStyle(fontSize: 11, color: AppColors.textGrey);
  static const TextStyle link = TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary);
}
