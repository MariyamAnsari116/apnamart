import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../utils/app_colors.dart';

// Grey shining boxes in the shape of the Home screen, shown while loading.
class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const LinearProgressIndicator(minHeight: 3, color: AppColors.primary, backgroundColor: Colors.transparent),
        Expanded(
          // Shimmer makes its child shine from left to right
          child: Shimmer.fromColors(
            baseColor: const Color(0xFFEAE6DA),
            highlightColor: const Color(0xFFF9F7F0),
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            box(80, 10, 5),
                            const SizedBox(height: 8),
                            box(150, 14, 6),
                          ],
                        ),
                      ),
                      box(40, 40, 20),
                    ],
                  ),
                  const SizedBox(height: 22),
                  box(double.infinity, 54, 16),
                  const SizedBox(height: 16),
                  box(double.infinity, 150, 22),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      box(120, 34, 17),
                      const SizedBox(width: 10),
                      box(140, 34, 17),
                    ],
                  ),
                  const SizedBox(height: 24),
                  box(130, 14, 6),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [box(66, 66, 18), box(66, 66, 18), box(66, 66, 18), box(66, 66, 18)],
                  ),
                  const SizedBox(height: 26),
                  box(100, 14, 6),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: box(double.infinity, 190, 20)),
                      const SizedBox(width: 12),
                      Expanded(child: box(double.infinity, 190, 20)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget box(double width, double height, double radius) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
