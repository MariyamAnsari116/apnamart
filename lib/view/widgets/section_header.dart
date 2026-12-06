import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

// A title with an optional "See all" text on the right.
// trailing = an extra small widget next to the title (for example the timer)
class SectionHeader extends StatelessWidget {
  final String title;
  final String actionText;
  final VoidCallback? onAction;
  final Widget? trailing;

  const SectionHeader({super.key, required this.title, this.actionText = '', this.onAction, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        if (trailing != null) const SizedBox(width: 10),
        if (trailing != null) trailing!,
        const Spacer(),
        if (actionText.isNotEmpty)
          InkWell(
            onTap: onAction,
            child: Text(
              actionText,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
          ),
      ],
    );
  }
}
