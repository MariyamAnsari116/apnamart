import 'package:flutter/material.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_decorations.dart';

// "You are offline" card with a Retry button (Home screen)
class NoConnectionCard extends StatelessWidget {
  final VoidCallback onRetry;

  const NoConnectionCard({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppDecorations.card(),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(color: AppColors.tileBread, shape: BoxShape.circle),
            child: Center(child: Image.asset(AppAssets.wifiOff, width: 22, color: AppColors.orange)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('You are offline', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                SizedBox(height: 2),
                Text(
                  'Check your internet and try again.',
                  style: TextStyle(fontSize: 11, color: AppColors.textGrey, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onRetry,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
