import 'package:flutter/material.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';

// Search box.
// If onTap is given, it is only a button that opens the Search screen.
// If controller is given, the user can type in it.
class SearchField extends StatelessWidget {
  final String hint;
  final VoidCallback? onTap;
  final TextEditingController? controller;
  final Function(String)? onChanged;
  final Function(String)? onSubmitted;
  final VoidCallback? onClear; // the small X button

  const SearchField({
    super.key,
    this.hint = 'Search milk, tomatoes, rice...',
    this.onTap,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    bool canType = controller != null;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: canType ? AppColors.primary : AppColors.border, width: canType ? 1.4 : 1),
        ),
        child: Row(
          children: [
            Image.asset(AppAssets.search, width: 18, color: AppColors.textGrey),
            const SizedBox(width: 10),
            Expanded(
              child: canType
                  ? TextField(
                      controller: controller,
                      autofocus: true,
                      style: const TextStyle(fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: hint,
                        hintStyle: const TextStyle(fontSize: 13, color: AppColors.hint),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      onChanged: onChanged,
                      onSubmitted: onSubmitted,
                    )
                  : Text(hint, style: const TextStyle(fontSize: 13, color: AppColors.hint)),
            ),
            if (canType && onClear != null && controller!.text.isNotEmpty)
              InkWell(
                onTap: onClear,
                child: Image.asset(AppAssets.close, width: 16, color: AppColors.textGrey),
              ),
          ],
        ),
      ),
    );
  }
}
