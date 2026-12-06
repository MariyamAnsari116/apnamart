import 'package:flutter/material.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';

// Small black message at the bottom of the screen.
// AppSnackbar.success(context, 'Saved') / .info(...) / .error(...)
class AppSnackbar {
  static void success(BuildContext context, String message) {
    show(context, message, AppAssets.checkCircle, const Color(0xFF7FD8A3));
  }

  static void info(BuildContext context, String message) {
    show(context, message, AppAssets.alertCircle, Colors.white);
  }

  static void error(BuildContext context, String message) {
    show(context, message, AppAssets.alertCircle, const Color(0xFFFF9C94));
  }

  static void show(BuildContext context, String message, String icon, Color iconColor) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textDark,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            Image.asset(icon, width: 18, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
