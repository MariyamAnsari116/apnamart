import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

// Example: "New to Apna Mart? Create an account"
class BottomLinkText extends StatelessWidget {
  final String text;
  final String linkText;
  final VoidCallback onTap;

  const BottomLinkText({super.key, required this.text, required this.linkText, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('$text ', style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey)),
        InkWell(
          onTap: onTap,
          child: Text(linkText, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}
