import 'package:flutter/material.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';

// The big rounded button of the app.
// isLoading = true shows a small loading circle instead of the text.
class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color color;
  final Color textColor;
  final Color borderColor;
  final double height;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.color = AppColors.primary,
    this.textColor = Colors.white,
    this.borderColor = Colors.transparent,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onPressed, // do nothing while loading
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: height,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.2, color: textColor),
                )
              : Text(
                  label,
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: textColor),
                ),
        ),
      ),
    );
  }
}

// A small green text that works like a button. Example: "Forgot password?"
class CustomTextButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color color;

  const CustomTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
      ),
    );
  }
}

// The back arrow at the top of a screen. It closes the screen.
class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Image.asset(AppAssets.back, width: 22, color: AppColors.textDark),
      ),
    );
  }
}

// The small green "+" button on product cards (grey when out of stock).
class AddButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool enabled;
  final double size;

  const AddButton({super.key, required this.onTap, this.enabled = true, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : AppColors.hint,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(child: Image.asset(AppAssets.plus, width: 18, color: Colors.white)),
      ),
    );
  }
}
