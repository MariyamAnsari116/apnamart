import 'package:flutter/material.dart';
import '../../models/product_category.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_decorations.dart';
import 'app_icon.dart';

// Small round category tile (Home screen, horizontal list)
class CategoryChipTile extends StatelessWidget {
  final ProductCategory category;
  final VoidCallback onTap;

  const CategoryChipTile({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 74,
        child: Column(
          children: [
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: category.tint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(child: AppImage(category.image, size: 40)),
            ),
            const SizedBox(height: 6),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

// Big category card (Categories screen grid): colored top, white bottom
class CategoryGridTile extends StatelessWidget {
  final ProductCategory category;
  final VoidCallback onTap;

  const CategoryGridTile({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: AppDecorations.card(),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: category.tint,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                  ),
                ),
                child: Center(child: AppImage(category.image, size: 70)),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(10, 7, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${category.itemCount} items',
                    style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
