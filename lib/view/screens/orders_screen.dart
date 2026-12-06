import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/order_controller.dart';
import '../../models/order.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../widgets/app_icon.dart';
import '../widgets/status_chip.dart';

// Tab 4: list of all orders of the user (live from Firestore "orders")
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<String> filters = ['All', 'In progress', 'Delivered'];
  int selectedFilter = 0;

  @override
  Widget build(BuildContext context) {
    List<AppOrder> allOrders = context.watch<OrderController>().orders;

    // keep only the orders of the selected filter
    List<AppOrder> orders = [];
    for (AppOrder order in allOrders) {
      if (selectedFilter == 0) {
        orders.add(order);
      } else if (selectedFilter == 1 && order.isActive()) {
        orders.add(order);
      } else if (selectedFilter == 2 && order.status == 'delivered') {
        orders.add(order);
      }
    }

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text('My orders', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          ),

          // filter chips
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: filters.length,
              itemBuilder: (context, index) {
                bool isSelected = index == selectedFilter;
                return InkWell(
                  onTap: () {
                    setState(() {
                      selectedFilter = index;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                    ),
                    child: Text(
                      filters[index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : AppColors.textDark,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: orders.isEmpty
                ? const Center(
                    child: Text('No orders here yet', style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      return orderCard(context, orders[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget orderCard(BuildContext context, AppOrder order) {
    // first 2 product names. Example: "Tomatoes, Milk and 2 more"
    String names = '';
    for (int i = 0; i < order.items.length && i < 2; i++) {
      names = names.isEmpty ? order.items[i].name : '$names, ${order.items[i].name}';
    }
    if (order.items.length > 2) {
      names = '$names and ${order.items.length - 2} more';
    }

    // how many pictures to show (max 3)
    int pictureCount = order.items.length > 3 ? 3 : order.items.length;

    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.orderDetail, arguments: order.id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order ${order.code()}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(Formatters.date(order.createdAt), style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey)),
                    ],
                  ),
                ),
                StatusChip(order: order),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // pictures on top of each other (Stack)
                SizedBox(
                  width: 28.0 * pictureCount + 18,
                  height: 44,
                  child: Stack(
                    children: [
                      for (int i = 0; i < pictureCount; i++)
                        Positioned(
                          left: i * 28.0,
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: order.items[i].tint,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Center(child: AppImage(order.items[i].image, size: 30)),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    names,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
                  ),
                ),
              ],
            ),
            const Divider(height: 22, color: AppColors.divider),
            Row(
              children: [
                Text('${order.itemCount()} items · Total', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                const Spacer(),
                Text(Formatters.money(order.total), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
