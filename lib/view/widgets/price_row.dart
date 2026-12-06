import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';

// One line of the bill. Example:   Subtotal ............ Rs. 1,010
class PriceRow extends StatelessWidget {
  final String label;
  final int amount;
  final bool isTotal; // big bold text for the total
  final bool isDiscount; // shows a minus sign, green color
  final bool showFree; // shows "Free" when amount is 0

  const PriceRow({
    super.key,
    required this.label,
    required this.amount,
    this.isTotal = false,
    this.isDiscount = false,
    this.showFree = false,
  });

  @override
  Widget build(BuildContext context) {
    String value = Formatters.money(amount);
    if (isDiscount) {
      value = '- ${Formatters.money(amount)}';
    }
    if (showFree && amount == 0) {
      value = 'Free';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)
                : const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          Text(
            value,
            style: isTotal
                ? const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)
                : TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDiscount ? AppColors.primary : AppColors.textDark,
                  ),
          ),
        ],
      ),
    );
  }
}
