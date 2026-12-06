import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

// The fixed "+92" box next to the mobile number field
class CountryCodeBox extends StatelessWidget {
  const CountryCodeBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Text('+92', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
    );
  }
}
