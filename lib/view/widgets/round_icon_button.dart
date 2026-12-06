import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

// White round button with an icon (Product detail top bar).
// badgeCount > 0 shows a small orange number on it (Stack + Positioned).
class RoundIconButton extends StatelessWidget {
  final String icon;
  final VoidCallback onTap;
  final Color iconColor;
  final int badgeCount;

  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.textDark,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 3))],
            ),
            child: Center(child: Image.asset(icon, width: 19, color: iconColor)),
          ),
          if (badgeCount > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
