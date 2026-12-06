import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../widgets/loading_dots.dart';

// First screen of the app. Green screen with the logo.
// After 3 seconds it opens the next screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(seconds: 3), goToNextScreen);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void goToNextScreen() {
    if (!mounted) return;
    // if a user is still logged in -> main screen, else -> onboarding
    bool loggedIn = context.read<AuthController>().isLoggedIn;
    if (loggedIn) {
      Navigator.pushReplacementNamed(context, AppRoutes.main);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          // two big circles in the background
          Positioned(
            top: -80,
            left: -70,
            child: Container(
              width: 260,
              height: 260,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primaryLight),
            ),
          ),
          Positioned(
            bottom: -110,
            right: -90,
            child: Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primaryDark),
            ),
          ),

          // logo, name and loading dots in the middle
          SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                const Spacer(flex: 5),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(child: Image.asset(AppAssets.cart, width: 36, color: AppColors.primary)),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Apna Mart',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Smart grocery shopping',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white),
                ),
                const Spacer(flex: 6),
                const LoadingDots(),
                const SizedBox(height: 12),
                const Text('Loading your fresh picks...', style: TextStyle(fontSize: 11, color: Colors.white)),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
