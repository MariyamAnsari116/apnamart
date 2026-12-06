import 'package:flutter/material.dart';
import '../../models/welcome_tile.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../components/custom_buttons.dart';
import '../widgets/welcome_tile_card.dart';

// Green screen with 4 picture tiles and two buttons: Create account / Log in
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    List<WelcomeTile> tiles = WelcomeTile.tiles;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // small logo and name
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Center(child: Image.asset(AppAssets.cart, width: 17, color: AppColors.primary)),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Apna Mart',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // 4 tiles in 2 columns. The right column starts a bit lower.
              Expanded(
                child: SingleChildScrollView(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            WelcomeTileCard(tile: tiles[0]),
                            const SizedBox(height: 12),
                            WelcomeTileCard(tile: tiles[2]),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Column(
                            children: [
                              WelcomeTileCard(tile: tiles[1]),
                              const SizedBox(height: 12),
                              WelcomeTileCard(tile: tiles[3]),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Fresh groceries, at\nyour door.',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white, height: 1.08),
              ),
              const SizedBox(height: 12),
              const Text(
                'Shop vegetables, dairy, pantry staples and more. Pay when your order arrives.',
                style: TextStyle(fontSize: 13, color: Colors.white, height: 1.45),
              ),
              const SizedBox(height: 22),

              CustomButton(
                label: 'Create account',
                color: AppColors.background,
                textColor: AppColors.primary,
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.register);
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                label: 'I already have an account',
                color: Colors.transparent,
                textColor: Colors.white,
                borderColor: const Color(0x8CFFFFFF),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.login);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
