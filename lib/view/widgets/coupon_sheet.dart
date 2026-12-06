import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/catalog_controller.dart';
import '../../models/coupon.dart';
import '../../utils/app_colors.dart';
import '../components/custom_buttons.dart';
import '../components/custom_textfields.dart';
import 'app_snackbar.dart';

// Bottom sheet to type a coupon code or pick one from the list.
// Call it like this: CouponSheet.show(context);
class CouponSheet {
  static void show(BuildContext context) {
    TextEditingController codeController = TextEditingController();
    List<Coupon> coupons = context.read<CatalogController>().coupons; // active coupons from Firestore

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // so the keyboard does not cover it
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          // move the sheet up when the keyboard opens
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(color: AppColors.dotGrey, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Apply a coupon code', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),

                // code box + Apply button
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(hint: 'Enter code', controller: codeController),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 92,
                      child: CustomButton(
                        label: 'Apply',
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          apply(context, codeController.text);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                const Text('Available coupons', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                if (coupons.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No coupons available right now.',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textGrey),
                    ),
                  ),
                for (Coupon coupon in coupons)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(coupon.code, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    subtitle: Text(
                      coupon.description,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
                    ),
                    trailing: const Text(
                      'Apply',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      apply(context, coupon.code);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // asks the CartController to check the code in Firestore
  static Future<void> apply(BuildContext context, String code) async {
    if (code.trim().isEmpty) return;
    String? error = await context.read<CartController>().applyCoupon(code.trim());
    if (!context.mounted) return;
    if (error == null) {
      AppSnackbar.success(context, 'Coupon ${code.trim().toUpperCase()} applied');
    } else {
      AppSnackbar.error(context, error);
    }
  }
}
