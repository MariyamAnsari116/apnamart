import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

// Page dots. The current page is a long green dot.
class OnboardingDots extends StatelessWidget {
  final int count;
  final int current;

  const OnboardingDots({super.key, required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < count; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == current ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == current ? AppColors.primary : AppColors.dotGrey,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
      ],
    );
  }
}
