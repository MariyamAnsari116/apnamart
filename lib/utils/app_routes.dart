import 'package:flutter/material.dart';
import '../models/address.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../view/screens/address_form_screen.dart';
import '../view/screens/addresses_screen.dart';
import '../view/screens/category_products_screen.dart';
import '../view/screens/checkout_screen.dart';
import '../view/screens/edit_profile_screen.dart';
import '../view/screens/forgot_password_screen.dart';
import '../view/screens/login_screen.dart';
import '../view/screens/main_shell_screen.dart';
import '../view/screens/offers_screen.dart';
import '../view/screens/onboarding_screen.dart';
import '../view/screens/order_detail_screen.dart';
import '../view/screens/order_placed_screen.dart';
import '../view/screens/product_detail_screen.dart';
import '../view/screens/register_screen.dart';
import '../view/screens/search_screen.dart';
import '../view/screens/splash_screen.dart';
import '../view/screens/track_order_screen.dart';
import '../view/screens/welcome_screen.dart';

// Names of all screens. Use them like: Navigator.pushNamed(context, AppRoutes.login);
class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String main = '/main';
  static const String offers = '/offers';
  static const String search = '/search';
  static const String categoryProducts = '/category';
  static const String productDetail = '/product';
  static const String checkout = '/checkout';
  static const String orderPlaced = '/order-placed';
  static const String orderDetail = '/order';
  static const String trackOrder = '/track-order';
  static const String editProfile = '/edit-profile';
  static const String addresses = '/addresses';
  static const String addressForm = '/address-form';

  // screens that need no data
  static Map<String, WidgetBuilder> routes = {
    splash: (context) => const SplashScreen(),
    onboarding: (context) => const OnboardingScreen(),
    welcome: (context) => const WelcomeScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),
    main: (context) => const MainShellScreen(),
    offers: (context) => const OffersScreen(),
    search: (context) => const SearchScreen(),
    checkout: (context) => const CheckoutScreen(),
    editProfile: (context) => const EditProfileScreen(),
    addresses: (context) => const AddressesScreen(),
  };

  // screens that need data (a product, a category, an order id or an address).
  // The data comes in settings.arguments.
  // Example: Navigator.pushNamed(context, AppRoutes.productDetail, arguments: product);
  static Route? onGenerateRoute(RouteSettings settings) {
    Object? data = settings.arguments;
    Widget? page;

    if (settings.name == categoryProducts) {
      page = CategoryProductsScreen(category: data as ProductCategory);
    } else if (settings.name == productDetail) {
      page = ProductDetailScreen(product: data as Product);
    } else if (settings.name == orderPlaced) {
      page = OrderPlacedScreen(orderNumber: data as String);
    } else if (settings.name == orderDetail) {
      page = OrderDetailScreen(orderNumber: data as String);
    } else if (settings.name == trackOrder) {
      page = TrackOrderScreen(orderNumber: data as String);
    } else if (settings.name == addressForm) {
      page = AddressFormScreen(address: data as Address?);
    }

    if (page == null) return null;
    return MaterialPageRoute(builder: (context) => page!, settings: settings);
  }
}
