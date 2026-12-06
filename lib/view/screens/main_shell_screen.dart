import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/nav_controller.dart';
import '../widgets/app_bottom_nav.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

// This screen holds the 5 tabs and the bottom bar.
// The selected tab is saved in NavController, so any screen can change it:
// context.read<NavController>().setIndex(2);  -> opens the Cart tab
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    NavController nav = context.watch<NavController>();
    int cartCount = context.watch<CartController>().lineCount;

    List<Widget> tabs = [
      const HomeScreen(),
      const CategoriesScreen(),
      const CartScreen(),
      const OrdersScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: tabs[nav.currentIndex],
      bottomNavigationBar: AppBottomNav(
        currentIndex: nav.currentIndex,
        cartCount: cartCount,
        onTap: (index) {
          nav.setIndex(index);
        },
      ),
    );
  }
}
