import 'package:flutter/material.dart';
import 'app_colors.dart';

// The white card style (rounded corners + soft shadow) used on many screens.
class AppDecorations {
  static BoxDecoration card({double radius = 18}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 5))],
    );
  }
}
