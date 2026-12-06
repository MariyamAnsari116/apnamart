import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/nav_controller.dart';
import '../../models/cart_item.dart';
import '../../models/coupon.dart';
import '../../models/product.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../components/custom_buttons.dart';
import '../widgets/app_icon.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/coupon_sheet.dart';
import '../widgets/dashed_box.dart';
import '../widgets/price_row.dart';
import '../widgets/quantity_stepper.dart';

// Tab 3: items in the cart, coupon, bill and checkout button.
// All data and the bill come from CartController (saved in Firestore "carts").
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  // ask "are you sure?" before removing an item
  Future<void> removeItem(BuildContext context, CartItem item, String name) async {
    bool yes = await ConfirmDialog.show(context, 'Remove from cart?', '$name will be removed from your cart.', 'Remove');
    if (yes && context.mounted) {
      context.read<CartController>().remove(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    CartController cart = context.watch<CartController>();

    if (cart.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    List<CartItem> items = cart.visibleItems;
    if (items.isEmpty) {
      return SafeArea(child: emptyCart(context));
    }

    Coupon? coupon = cart.coupon;

    return SafeArea(
      child: Column(
        children: [
          // title
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('My cart', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                const Spacer(),
                Text('${cart.itemCount} items', style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                freeDeliveryBox(cart),
                const SizedBox(height: 12),
                for (CartItem item in items) cartItemCard(context, cart, item),
                DashedBox(
                  onTap: () {
                    if (coupon == null) {
                      CouponSheet.show(context);
                    } else {
                      cart.removeCoupon(); // tap again to remove the coupon
                    }
                  },
                  child: Row(
                    children: [
                      Image.asset(AppAssets.ticket, width: 18, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          coupon == null ? 'Apply a coupon code' : '${coupon.code} applied · tap to remove',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                      Image.asset(
                        coupon == null ? AppAssets.chevronRight : AppAssets.close,
                        width: 16,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // bill at the bottom
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              boxShadow: [BoxShadow(color: Color(0x12000000), blurRadius: 16, offset: Offset(0, -4))],
            ),
            child: Column(
              children: [
                PriceRow(label: 'Subtotal', amount: cart.subtotal),
                PriceRow(label: 'Delivery fee', amount: cart.deliveryFee, showFree: true),
                if (cart.discount > 0)
                  PriceRow(label: 'Discount (${coupon!.code})', amount: cart.discount, isDiscount: true),
                const Divider(height: 14, color: AppColors.divider),
                PriceRow(label: 'Total', amount: cart.total, isTotal: true),
                const SizedBox(height: 10),
                CustomButton(
                  label: 'Proceed to checkout',
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.checkout);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyCart(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('My cart', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 130,
                    height: 130,
                    decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
                    child: Center(child: Image.asset(AppAssets.cart, width: 52, color: AppColors.primary)),
                  ),
                  const SizedBox(height: 20),
                  const Text('Your cart is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text(
                    'Add fresh groceries from the home screen\nand they will show up here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 180,
                    child: CustomButton(
                      label: 'Start shopping',
                      onPressed: () {
                        context.read<NavController>().setIndex(0);
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () {
                      context.read<NavController>().setIndex(3);
                    },
                    child: const Text(
                      'View past orders',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget freeDeliveryBox(CartController cart) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.successLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(AppAssets.truck, width: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cart.isFreeDelivery
                      ? 'You have unlocked free delivery'
                      : 'Add ${Formatters.money(cart.remainingForFreeDelivery)} more for free delivery',
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: cart.freeDeliveryProgress,
            minHeight: 5,
            color: AppColors.primary,
            backgroundColor: Colors.white,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget cartItemCard(BuildContext context, CartController cart, CartItem item) {
    Product product = cart.productOf(item)!; // visibleItems only has items with a product
    int price = cart.unitPrice(item);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(color: product.tint, borderRadius: BorderRadius.circular(14)),
            child: Center(child: AppImage(product.image, size: 46)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(product.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                    InkWell(
                      onTap: () {
                        removeItem(context, item, product.name);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Image.asset(AppAssets.trash, width: 16, color: AppColors.error),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${item.packLabel} · ${Formatters.money(price)}',
                  style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      Formatters.money(price * item.quantity),
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    QuantityStepper(
                      quantity: item.quantity,
                      onMinus: () {
                        if (item.quantity == 1) {
                          removeItem(context, item, product.name);
                        } else {
                          cart.setQuantity(item, item.quantity - 1);
                        }
                      },
                      onPlus: () {
                        cart.setQuantity(item, item.quantity + 1);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
