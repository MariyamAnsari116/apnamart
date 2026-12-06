import 'package:flutter/material.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';

// One page of the Onboarding screen.
class OnboardingItem {
  String title;
  String subtitle;
  String illustration; // big picture
  String badgeTopLeft; // small picture top left
  String badgeBottomRight; // small picture bottom right
  Color backgroundColor;

  OnboardingItem({
    required this.title,
    required this.subtitle,
    required this.illustration,
    required this.badgeTopLeft,
    required this.badgeBottomRight,
    required this.backgroundColor,
  });

  // the 3 pages
  static List<OnboardingItem> items = [
    OnboardingItem(
      title: 'Fresh from the farm',
      subtitle: 'Vegetables, fruit and dairy picked daily and checked before they leave the store.',
      illustration: AppAssets.tomato,
      badgeTopLeft: AppAssets.leaf,
      badgeBottomRight: AppAssets.milk,
      backgroundColor: AppColors.tileTomato,
    ),
    OnboardingItem(
      title: 'Everything in one place',
      subtitle: 'Dairy, bakery and pantry staples from one store, so you shop once instead of many times.',
      illustration: AppAssets.milk,
      badgeTopLeft: AppAssets.bread,
      badgeBottomRight: AppAssets.tomato,
      backgroundColor: AppColors.tileMilk,
    ),
    OnboardingItem(
      title: 'Pay when it arrives',
      subtitle: 'Track your order live and pay cash on delivery when it reaches your door.',
      illustration: AppAssets.bread,
      badgeTopLeft: AppAssets.leaf,
      badgeBottomRight: AppAssets.milk,
      backgroundColor: AppColors.tileBread,
    ),
  ];
}
