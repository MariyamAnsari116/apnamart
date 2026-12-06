import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../components/custom_buttons.dart';
import 'app_icon.dart';

// One product in a row (search results): picture, name, price and + button
class ProductRowTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const ProductRowTile({super.key, required this.product, required this.onTap, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(color: product.tint, borderRadius: BorderRadius.circular(14)),
              child: Center(child: AppImage(product.image, size: 44)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    '${product.unit} · ${product.inStock() ? 'In stock' : 'Out of stock'}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 4),
                  Text(Formatters.money(product.price), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            AddButton(onTap: onAdd, enabled: product.inStock(), size: 38),
          ],
        ),
      ),
    );
  }
}
