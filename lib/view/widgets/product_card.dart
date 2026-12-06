import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_decorations.dart';
import '../../utils/formatters.dart';
import '../components/custom_buttons.dart';
import 'product_art.dart';

// Product card: picture, name, unit, price and the + button.
// The parent widget (grid or list) gives it its width and height.
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const ProductCard({super.key, required this.product, required this.onTap, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: AppDecorations.card(radius: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: ProductArt(product: product)),
            const SizedBox(height: 8),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
            Text(product.unit, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(Formatters.money(product.price), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                      if (product.oldPrice > product.price)
                        Text(
                          Formatters.money(product.oldPrice),
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textGrey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),
                ),
                AddButton(onTap: onAdd, enabled: product.inStock()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
