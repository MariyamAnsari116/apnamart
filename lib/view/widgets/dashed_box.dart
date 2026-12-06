import 'package:flutter/material.dart';

// Light green box with a thin green border (used for "Apply a coupon" and "Add address")
class DashedBox extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const DashedBox({super.key, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0x80E4F1E8),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x8C1E6B45), width: 1.2),
        ),
        child: child,
      ),
    );
  }
}
