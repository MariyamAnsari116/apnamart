import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/order_controller.dart';
import '../../models/order.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../components/custom_buttons.dart';
import '../widgets/app_icon.dart';
import '../widgets/price_row.dart';
import '../widgets/status_chip.dart';

// Full details of one order: status steps, items, bill and address.
// The order is live: if the shop changes the status in Firebase, this screen updates.
class OrderDetailScreen extends StatelessWidget {
  final String orderNumber; // id of the order document

  const OrderDetailScreen({super.key, required this.orderNumber});

  @override
  Widget build(BuildContext context) {
    AppOrder? order = context.watch<OrderController>().byId(orderNumber);

    if (order == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.primary)));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 20, 8),
              child: Row(
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Order ${order.code()}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        Text(
                          'Placed ${Formatters.date(order.createdAt)}',
                          style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey),
                        ),
                      ],
                    ),
                  ),
                  StatusChip(order: order),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                children: [
                  // track button only for running orders
                  if (order.isActive())
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: CustomButton(
                        label: 'Track on map',
                        onPressed: () {
                          Navigator.pushNamed(context, AppRoutes.trackOrder, arguments: order.id);
                        },
                      ),
                    ),

                  // status steps
                  whiteBox(Column(children: statusSteps(order))),
                  const SizedBox(height: 14),

                  // items and bill
                  whiteBox(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Items', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 12),
                        for (OrderItem item in order.items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: item.tint,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Center(child: AppImage(item.image, size: 28)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.name, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                                      Text(
                                        '${item.quantity} × ${item.packLabel}',
                                        style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  Formatters.money(item.total()),
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                        const Divider(height: 8, color: AppColors.divider),
                        PriceRow(label: 'Subtotal', amount: order.subtotal),
                        PriceRow(label: 'Delivery fee', amount: order.deliveryFee, showFree: true),
                        if (order.discount > 0) PriceRow(label: 'Discount', amount: order.discount, isDiscount: true),
                        const SizedBox(height: 4),
                        PriceRow(label: 'Total', amount: order.total, isTotal: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // address, time and payment
                  whiteBox(
                    Column(
                      children: [
                        infoRow('Deliver to', '${order.addressLabel}\n${order.addressText}'),
                        const SizedBox(height: 10),
                        infoRow('Delivery time', order.deliverySlot),
                        const SizedBox(height: 10),
                        infoRow('Payment', order.paymentMethod),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget whiteBox(Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: child,
    );
  }

  Widget infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
        const SizedBox(width: 20),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, height: 1.4),
          ),
        ),
      ],
    );
  }

  // the 4 steps of an order.
  // step state: 'done' (green circle), 'now' (green ring) or 'wait' (grey ring)
  List<Widget> statusSteps(AppOrder order) {
    if (order.status == 'cancelled') {
      return [
        stepRow('Order placed', Formatters.time(order.createdAt), 'done', false),
        stepRow('Cancelled', 'This order was cancelled', 'cancel', true),
      ];
    }

    // stage: 1 = in progress, 2 = on the way, 3 = delivered
    int stage = 1;
    if (order.status == 'onTheWay') stage = 2;
    if (order.status == 'delivered') stage = 3;

    // times shown in the steps
    DateTime packedAt = order.packedAt();
    DateTime arrivalAt = order.arrivalAt();

    String onTheWayText = 'Pending';
    if (stage == 2) onTheWayText = 'Arriving by about ${Formatters.time(arrivalAt)}';
    if (stage == 3) onTheWayText = Formatters.time(arrivalAt);

    return [
      stepRow('Order placed', Formatters.time(order.createdAt), 'done', false),
      stepRow('Packed at store', Formatters.time(packedAt), stepState(1, stage), false),
      stepRow('On the way', onTheWayText, stepState(2, stage), false),
      stepRow('Delivered', stage == 3 ? Formatters.time(arrivalAt) : 'Pending', stage == 3 ? 'done' : 'wait', true),
    ];
  }

  // before the stage = done, the stage itself = now, after = wait
  String stepState(int step, int stage) {
    if (step < stage) return 'done';
    if (step == stage) return 'now';
    return 'wait';
  }

  // one step: circle + line on the left, text on the right
  Widget stepRow(String title, String subtitle, String state, bool isLast) {
    bool isDone = state == 'done';
    Color ringColor = AppColors.primary;
    if (state == 'wait') ringColor = AppColors.dotGrey;
    if (state == 'cancel') ringColor = AppColors.error;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? AppColors.primary : Colors.white,
                border: Border.all(color: ringColor, width: 2),
              ),
              child: isDone
                  ? Center(child: Image.asset(AppAssets.check, width: 10, color: Colors.white))
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 30,
                color: isDone ? AppColors.primary : AppColors.divider,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: state == 'wait' ? AppColors.textGrey : AppColors.textDark,
                  ),
                ),
                Text(subtitle, style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
