import 'package:flutter/material.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';

// "I agree to the Terms of Service" checkbox made with a Container
class TermsCheckbox extends StatelessWidget {
  final bool value;
  final VoidCallback onTap;

  const TermsCheckbox({super.key, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: value ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: value ? AppColors.primary : AppColors.dotGrey, width: 1.4),
            ),
            child: value ? Center(child: Image.asset(AppAssets.check, width: 12, color: Colors.white)) : null,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'I agree to the Terms of Service and Privacy Policy.',
              style: TextStyle(fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }
}
