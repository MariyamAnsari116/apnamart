import 'package:flutter/material.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';

// The bottom bar with 5 tabs. The cart tab shows the number of items.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final int cartCount;
  final Function(int) onTap;

  const AppBottomNav({super.key, required this.currentIndex, required this.cartCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    List<String> names = ['Home', 'Categories', 'Cart', 'Orders', 'Profile'];
    List<String> icons = [AppAssets.home, AppAssets.categories, AppAssets.cart, AppAssets.orders, AppAssets.profile];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (int i = 0; i < 5; i++)
                Expanded(
                  child: InkWell(
                    onTap: () {
                      onTap(i);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Stack: the orange number sits on top of the cart icon
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Image.asset(
                              icons[i],
                              width: 23,
                              color: i == currentIndex ? AppColors.primary : const Color(0xFF5C605A),
                            ),
                            if (i == 2 && cartCount > 0)
                              Positioned(
                                right: -9,
                                top: -7,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                                  child: Center(
                                    child: Text(
                                      '$cartCount',
                                      style: const TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          names[i],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: i == currentIndex ? FontWeight.w800 : FontWeight.w500,
                            color: i == currentIndex ? AppColors.primary : const Color(0xFF5C605A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
