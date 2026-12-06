import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import 'app_icon.dart';

// The colored picture box of a product, with the badge ("-18%" / "New")
// on the top left and the rating on the bottom right (Stack + Positioned).
class ProductArt extends StatelessWidget {
  final Product product;

  const ProductArt({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    String badgeText = product.badge;
    if (badgeText.isEmpty && product.discountPercent() > 0) {
      badgeText = '-${product.discountPercent()}%';
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: product.tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Center(child: AppImage(product.image, size: 70)),
          if (badgeText.isNotEmpty)
            Positioned(
              left: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
            ),
          Positioned(
            right: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(AppAssets.star, width: 11),
                  const SizedBox(width: 3),
                  Text('${product.rating}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
