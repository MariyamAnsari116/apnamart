import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/address_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/nav_controller.dart';
import '../../models/user_model.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../widgets/app_snackbar.dart';

// Tab 5: user info, menu and logout
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> logout(BuildContext context) async {
    await context.read<AuthController>().logout();
    if (!context.mounted) return;
    context.read<NavController>().setIndex(0); // next login starts on Home
    // open the welcome screen and remove all old screens
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.welcome, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    UserModel? user = context.watch<AuthController>().user;
    int addressCount = context.watch<AddressController>().addresses.length;

    if (user == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          const Text('Profile', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),

          // user card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 5))],
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      Formatters.initials(user.name),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(user.email, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                      if (user.phone.isNotEmpty)
                        Text('+92 ${user.phone}', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // menu
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                menuRow(AppAssets.profile, 'Personal information', 'Name, email and phone', () {
                  Navigator.pushNamed(context, AppRoutes.editProfile);
                }),
                const Divider(height: 1, indent: 62, color: AppColors.divider),
                menuRow(AppAssets.pin, 'Delivery addresses', '$addressCount saved addresses', () {
                  Navigator.pushNamed(context, AppRoutes.addresses);
                }),
                const Divider(height: 1, indent: 62, color: AppColors.divider),
                menuRow(AppAssets.orders, 'My orders', 'Track and review past orders', () {
                  context.read<NavController>().setIndex(3);
                }),
                const Divider(height: 1, indent: 62, color: AppColors.divider),
                menuRow(AppAssets.card, 'Payment method', 'Cash on Delivery', () {
                  AppSnackbar.info(context, 'Cash on Delivery is the only method for now');
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // logout button
          InkWell(
            onTap: () {
              logout(context);
            },
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF1CFCA), width: 1.2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(AppAssets.logout, width: 17),
                  const SizedBox(width: 8),
                  const Text('Log out', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // one row of the menu
  Widget menuRow(String icon, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(child: Image.asset(icon, width: 17, color: AppColors.primary)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                  Text(subtitle, style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey)),
                ],
              ),
            ),
            Image.asset(AppAssets.chevronRight, width: 16, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}
