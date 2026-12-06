import 'package:flutter/material.dart';
import '../../models/hero_banner.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import 'app_icon.dart';

// Green banner on the Home screen: text on the left, two pictures on the right.
class HeroBannerCard extends StatelessWidget {
  final HeroBanner banner;
  final VoidCallback onTap;

  const HeroBannerCard({super.key, required this.banner, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        children: [
          // back picture and front picture
          Positioned(right: 4, top: 4, child: pictureTile(banner.imageBack, AppColors.tileLeaf, 78)),
          Positioned(right: 50, bottom: 2, child: pictureTile(banner.imageFront, AppColors.tileTomato, 60)),

          // text and button
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.tileBread,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  banner.tag,
                  style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: AppColors.orange),
                ),
              ),
              SizedBox(
                width: 170,
                child: Text(
                  banner.title,
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Colors.white, height: 1.08),
                ),
              ),
              InkWell(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        banner.buttonLabel,
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.primary),
                      ),
                      const SizedBox(width: 4),
                      Image.asset(AppAssets.arrowRight, width: 12, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget pictureTile(String picture, Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: Center(child: AppImage(picture, size: size * 0.7)),
    );
  }
}
