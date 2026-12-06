import 'package:flutter/material.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';

// One colored picture tile on the Welcome screen.
class WelcomeTile {
  String illustration;
  Color color;

  WelcomeTile({required this.illustration, required this.color});

  // the 4 tiles
  static List<WelcomeTile> tiles = [
    WelcomeTile(illustration: AppAssets.tomato, color: AppColors.tileTomato),
    WelcomeTile(illustration: AppAssets.milk, color: AppColors.tileMilk),
    WelcomeTile(illustration: AppAssets.leaf, color: AppColors.tileLeaf),
    WelcomeTile(illustration: AppAssets.bread, color: AppColors.tileBread),
  ];
}
