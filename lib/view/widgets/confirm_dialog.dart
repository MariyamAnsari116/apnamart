import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

// "Are you sure?" pop-up. Returns true when the user taps the red button.
// Example: bool yes = await ConfirmDialog.show(context, 'Remove item?', '...', 'Remove');
class ConfirmDialog {
  static Future<bool> show(BuildContext context, String title, String message, String confirmText) async {
    bool? answer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          content: Text(message, style: const TextStyle(fontSize: 13, color: AppColors.textGrey)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel', style: TextStyle(color: AppColors.textDark)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(confirmText, style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );
    return answer == true; // null (tapped outside) counts as "no"
  }
}
