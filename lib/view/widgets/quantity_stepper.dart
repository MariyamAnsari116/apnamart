import 'package:flutter/material.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';

// The  [ -  2  + ]  box to change quantity.
// onMinus and onPlus are functions given by the screen.
class QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const QuantityStepper({super.key, required this.quantity, required this.onMinus, required this.onPlus});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      width: 104,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onMinus,
            child: SizedBox(
              width: 32,
              height: 38,
              child: Center(child: Image.asset(AppAssets.minus, width: 14, color: AppColors.textDark)),
            ),
          ),
          Expanded(
            child: Center(
              child: Text('$quantity', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            ),
          ),
          InkWell(
            onTap: onPlus,
            child: SizedBox(
              width: 32,
              height: 38,
              child: Center(child: Image.asset(AppAssets.plus, width: 14, color: AppColors.textDark)),
            ),
          ),
        ],
      ),
    );
  }
}
