import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/nav_controller.dart';
import '../../controllers/order_controller.dart';
import '../../models/order.dart';
import '../../models/user_model.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../components/custom_buttons.dart';

// "Order placed!" success screen.
// orderNumber = the id of the new order document in Firestore.
class OrderPlacedScreen extends StatelessWidget {
  final String orderNumber;

  const OrderPlacedScreen({super.key, required this.orderNumber});

  // last 2 parts of the address. Example: "Gulberg III, Lahore"
  String shortAddress(String text) {
    List<String> parts = text.split(', ');
    if (parts.length > 2) {
      return '${parts[parts.length - 2]}, ${parts[parts.length - 1]}';
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    UserModel? user = context.watch<AuthController>().user;
    // the order comes from the live "orders" list of OrderController
    AppOrder? order = context.watch<OrderController>().byId(orderNumber);
    String firstName = user == null ? 'there' : user.firstName();

    if (order == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.primary)));
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 30),
              // green tick in two circles
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
                child: Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    child: Center(child: Image.asset(AppAssets.check, width: 34, color: Colors.white)),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Text('Order placed!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'Thank you, $firstName. We are packing your groceries and will deliver them within 2 hours.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: AppColors.textGrey, height: 1.45),
                ),
              ),
              const SizedBox(height: 22),

              // order details box
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    infoRow('Order number', order.code()),
                    infoRow('Items', '${order.itemCount()} items'),
                    infoRow('Payment', order.paymentMethod),
                    infoRow('Deliver to', '${order.addressLabel} · ${shortAddress(order.addressText)}'),
                    const Divider(height: 14, color: AppColors.divider),
                    infoRow('Total to pay', Formatters.money(order.total), isBig: true),
                  ],
                ),
              ),
              const Spacer(),

              CustomButton(
                label: 'View order',
                onPressed: () {
                  Navigator.pushReplacementNamed(context, AppRoutes.orderDetail, arguments: orderNumber);
                },
              ),
              const SizedBox(height: 10),
              CustomButton(
                label: 'Continue shopping',
                color: Colors.white,
                textColor: AppColors.textDark,
                borderColor: AppColors.border,
                onPressed: () {
                  context.read<NavController>().setIndex(0);
                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (route) => false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget infoRow(String label, String value, {bool isBig = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: isBig ? 17 : 11.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
