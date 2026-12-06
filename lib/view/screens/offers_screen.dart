import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/catalog_controller.dart';
import '../../models/coupon.dart';
import '../../models/product.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../components/custom_buttons.dart';
import '../widgets/app_icon.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/countdown_builder.dart';
import '../widgets/product_card.dart';

// Deal of the day, coupons and products on sale (all from CatalogController)
class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  void openProduct(BuildContext context, Product product) {
    Navigator.pushNamed(context, AppRoutes.productDetail, arguments: product);
  }

  @override
  Widget build(BuildContext context) {
    CatalogController catalog = context.watch<CatalogController>();
    Product? deal = catalog.dealOfTheDay;
    List<Product> onSale = catalog.flashDeals; // products with an old price

    Widget content;
    if (catalog.isLoading) {
      content = const Center(child: CircularProgressIndicator(color: AppColors.primary));
    } else if (catalog.hasError) {
      content = const Center(
        child: Text('Something went wrong. Please check your internet.', style: TextStyle(color: AppColors.textGrey)),
      );
    } else {
      content = ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          if (deal != null) dealCard(context, deal),
          const SizedBox(height: 22),

          const Text('Coupons for you', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          if (catalog.coupons.isEmpty)
            const Text('No coupons available right now.', style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
          for (Coupon coupon in catalog.coupons) couponCard(context, coupon),
          const SizedBox(height: 14),

          const Text('On sale now', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true, // grid inside a ListView
            physics: const NeverScrollableScrollPhysics(),
            itemCount: onSale.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (context, index) {
              Product product = onSale[index];
              return ProductCard(
                product: product,
                onTap: () {
                  openProduct(context, product);
                },
                onAdd: () {
                  context.read<CartController>().add(product);
                  AppSnackbar.success(context, '${product.name} added to cart');
                },
              );
            },
          ),
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(14, 8, 20, 4),
              child: Row(
                children: [
                  CustomBackButton(),
                  SizedBox(width: 8),
                  Text('Offers & deals', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Widget dealCard(BuildContext context, Product deal) {
    return InkWell(
      onTap: () {
        openProduct(context, deal);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DEAL OF THE DAY',
                    style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: AppColors.tileBread),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${deal.name} ${deal.unit}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        Formatters.money(deal.price),
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      if (deal.oldPrice > deal.price)
                        Text(
                          Formatters.money(deal.oldPrice),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFB9D6C6),
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  CountdownBuilder(
                    builder: (timeText) {
                      return Text(
                        'Ends in $timeText',
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white),
                      );
                    },
                  ),
                ],
              ),
            ),
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AppColors.tileYellow,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(child: AppImage(deal.image, size: 62)),
            ),
          ],
        ),
      ),
    );
  }

  Widget couponCard(BuildContext context, Coupon coupon) {
    bool isFlat = coupon.type == 'flat';
    Color color = isFlat ? AppColors.primary : AppColors.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          // left colored part
          Container(
            width: 82,
            height: 104,
            decoration: BoxDecoration(
              color: isFlat ? AppColors.successLight : AppColors.tileBread,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                bottomLeft: Radius.circular(18),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(coupon.badgeTop, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color)),
                Text(coupon.badgeBottom, style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: color)),
              ],
            ),
          ),
          // right part with text
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(coupon.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(
                    coupon.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(coupon.code, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        onTap: () async {
                          // copy the code to the phone clipboard
                          await Clipboard.setData(ClipboardData(text: coupon.code));
                          if (!context.mounted) return;
                          AppSnackbar.success(context, 'Code ${coupon.code} copied');
                        },
                        child: const Text(
                          'Copy code',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
