import 'package:flutter/material.dart';
import '../../models/onboarding_item.dart';
import '../../utils/app_colors.dart';
import 'app_icon.dart';

// Big colored card of an onboarding page: one big picture in the middle
// and two small tilted pictures in the corners (Stack + Positioned).
class OnboardingCard extends StatelessWidget {
  final OnboardingItem item;

  const OnboardingCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: item.backgroundColor,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.onboardingInner,
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 24, offset: Offset(0, 12))],
              ),
              child: Center(child: AppImage(item.illustration, size: 90)),
            ),
          ),
          Positioned(top: 22, left: 20, child: badge(item.badgeTopLeft, -0.12)),
          Positioned(bottom: 34, right: 22, child: badge(item.badgeBottomRight, 0.12)),
        ],
      ),
    );
  }

  // small white box with a picture, a little bit turned (angle)
  Widget badge(String picture, double angle) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 12, offset: Offset(0, 6))],
        ),
        child: Center(child: AppImage(picture, size: 36)),
      ),
    );
  }
}
