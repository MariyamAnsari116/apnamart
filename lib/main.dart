import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'controllers/address_controller.dart';
import 'controllers/auth_controller.dart';
import 'controllers/cart_controller.dart';
import 'controllers/catalog_controller.dart';
import 'controllers/connectivity_controller.dart';
import 'controllers/nav_controller.dart';
import 'controllers/order_controller.dart';
import 'controllers/product_search_controller.dart';
import 'controllers/session_binder.dart';
import 'firebase_options.dart';
import 'services/local_storage_service.dart';
import 'utils/app_routes.dart';
import 'utils/app_theme.dart';
import 'view/screens/firebase_setup_screen.dart';

void main() async {
  // needed before using Firebase and other plugins
  WidgetsFlutterBinding.ensureInitialized();

  // the app works only standing up (portrait)
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // 1. connect to our Firebase project
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    // Firebase is not set up (for example on iOS): show the setup steps
    runApp(FirebaseSetupApp(error: e.toString()));
    return;
  }

  // 2. delete old data of the first app version from the phone
  await LocalStorage().clearLegacyData();

  // 3. make the controllers
  AuthController auth = AuthController();
  CatalogController catalog = CatalogController();
  CartController cart = CartController(catalog);
  AddressController addresses = AddressController();
  OrderController orders = OrderController();

  catalog.loadHome(); // start reading products, categories, banners, coupons
  await auth.init(); // is a user still logged in from last time?

  // 4. load the cart, addresses and orders of the logged in user
  SessionBinder(auth, cart, addresses, orders);

  // 5. start the app. MultiProvider gives the controllers to all screens.
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: catalog),
        ChangeNotifierProvider.value(value: cart),
        ChangeNotifierProvider.value(value: addresses),
        ChangeNotifierProvider.value(value: orders),
        ChangeNotifierProvider(create: (context) => NavController()),
        ChangeNotifierProvider(create: (context) => ProductSearchController()),
        ChangeNotifierProvider(create: (context) => ConnectivityController()),
      ],
      child: const ApnaMartApp(),
    ),
  );
}

class ApnaMartApp extends StatelessWidget {
  const ApnaMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Apna Mart',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes, // screens without data
      onGenerateRoute: AppRoutes.onGenerateRoute, // screens that need data
    );
  }
}
