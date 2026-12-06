import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../../utils/app_colors.dart';

// Small colored label with the order status ("On the way", "Delivered" ...)
class StatusChip extends StatelessWidget {
  final AppOrder order;

  const StatusChip({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    // blue for running orders
    Color background = const Color(0xFFDCE8F7);
    Color textColor = AppColors.blueText;

    if (order.status == 'delivered') {
      background = AppColors.successLight;
      textColor = AppColors.primary;
    } else if (order.status == 'cancelled') {
      background = AppColors.redLight;
      textColor = AppColors.error;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(10)),
      child: Text(
        order.statusText(),
        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: textColor),
      ),
    );
  }
}
