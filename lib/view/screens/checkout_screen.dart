import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/address_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/order_controller.dart';
import '../../models/address.dart';
import '../../models/cart_item.dart';
import '../../models/delivery_slot.dart';
import '../../models/product.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../components/custom_buttons.dart';
import '../widgets/auth_banner.dart';
import '../widgets/price_row.dart';

// Choose address, delivery time and place the order.
// The bill comes from CartController, the addresses from AddressController.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String? selectedAddressId;
  int selectedSlot = 0;
  String errorMessage = '';

  Future<void> placeOrder(Address? address) async {
    if (address == null) {
      setState(() {
        errorMessage = 'Please add or choose a delivery address.';
      });
      return;
    }
    setState(() {
      errorMessage = '';
    });

    CartController cart = context.read<CartController>();
    try {
      // the Firestore transaction checks prices, stock and coupon again
      String orderId = await context.read<OrderController>().placeOrder(
            user: context.read<AuthController>().user!,
            cartItems: cart.visibleItems,
            address: address,
            couponCode: cart.coupon?.code,
            deliverySlot: DeliverySlot.slots[selectedSlot].text(),
          );
      cart.clearAfterOrder();
      if (!mounted) return;
      // open the success screen and close the checkout screen
      Navigator.pushReplacementNamed(context, AppRoutes.orderPlaced, arguments: orderId);
    } catch (e) {
      // our own message, for example "Only 2 of Fresh Milk left."
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    CartController cart = context.watch<CartController>();
    List<Address> addresses = context.watch<AddressController>().addresses;
    bool isPlacing = context.watch<OrderController>().isPlacing;

    // the chosen address. The first time we choose the default (first) address.
    Address? selectedAddress;
    for (Address address in addresses) {
      if (address.id == selectedAddressId) selectedAddress = address;
    }
    if (selectedAddress == null && addresses.isNotEmpty) {
      selectedAddress = addresses[0];
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(14, 8, 20, 8),
              child: Row(
                children: [
                  CustomBackButton(),
                  SizedBox(width: 8),
                  Text('Checkout', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  if (errorMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: AuthBanner(message: errorMessage),
                    ),

                  // ---- addresses ----
                  title('Delivery address'),
                  for (Address address in addresses)
                    optionCard(
                      title: address.label,
                      subtitle: address.shortText(),
                      isSelected: selectedAddress != null && selectedAddress.id == address.id,
                      onTap: () {
                        setState(() {
                          selectedAddressId = address.id;
                        });
                      },
                    ),
                  InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.addressForm);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(AppAssets.plus, width: 14, color: AppColors.primary),
                          const SizedBox(width: 6),
                          const Text(
                            'Add a new address',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ---- delivery time ----
                  title('Delivery time'),
                  Row(
                    children: [
                      for (int i = 0; i < DeliverySlot.slots.length; i++)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i == DeliverySlot.slots.length - 1 ? 0 : 10),
                            child: slotBox(i),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ---- payment ----
                  title('Payment method'),
                  optionCard(
                    title: 'Cash on Delivery',
                    subtitle: 'Pay in cash when your order arrives',
                    isSelected: true,
                    onTap: () {},
                  ),
                  optionCard(
                    title: 'Debit / Credit card',
                    subtitle: 'Not available yet',
                    isSelected: false,
                    isDisabled: true,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),

                  // ---- summary ----
                  title('Order summary'),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        for (CartItem item in cart.visibleItems) summaryLine(cart, item),
                        const Divider(height: 16, color: AppColors.divider),
                        PriceRow(label: 'Subtotal', amount: cart.subtotal),
                        PriceRow(label: 'Delivery fee', amount: cart.deliveryFee, showFree: true),
                        if (cart.discount > 0) PriceRow(label: 'Discount', amount: cart.discount, isDiscount: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // bottom: total and place order button
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.divider)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total to pay', style: TextStyle(fontSize: 10.5, color: AppColors.textGrey)),
                        Text(Formatters.money(cart.total), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: CustomButton(
                        label: 'Place order',
                        isLoading: isPlacing,
                        onPressed: () {
                          placeOrder(selectedAddress);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // "Fresh Milk × 2 ........ Rs. 640"
  Widget summaryLine(CartController cart, CartItem item) {
    Product? product = cart.productOf(item);
    String name = product == null ? '' : product.name;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text('$name × ${item.quantity}', style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
          ),
          Text(
            Formatters.money(cart.unitPrice(item) * item.quantity),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget title(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
    );
  }

  Widget slotBox(int index) {
    bool isSelected = index == selectedSlot;
    return InkWell(
      onTap: () {
        setState(() {
          selectedSlot = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.successLight : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 1.4 : 1.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DeliverySlot.slots[index].title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(DeliverySlot.slots[index].time, style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
          ],
        ),
      ),
    );
  }

  // a box with a round radio circle, title and subtitle
  Widget optionCard({
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
    bool isDisabled = false, // grey card that can not be chosen
  }) {
    Color background = isSelected ? AppColors.successLight : Colors.white;
    if (isDisabled) {
      background = AppColors.disabled;
    }

    return InkWell(
      onTap: isDisabled ? null : onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 1.4 : 1.1),
        ),
        child: Row(
          children: [
            // radio circle
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: isSelected ? AppColors.primary : AppColors.dotGrey, width: 1.5),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: isDisabled ? AppColors.textGrey : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
