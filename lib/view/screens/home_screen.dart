import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/address_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/catalog_controller.dart';
import '../../controllers/nav_controller.dart';
import '../../models/address.dart';
import '../../models/hero_banner.dart';
import '../../models/product.dart';
import '../../models/product_category.dart';
import '../../models/user_model.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/category_tile.dart';
import '../widgets/countdown_builder.dart';
import '../widgets/hero_banner_card.dart';
import '../widgets/home_shimmer.dart';
import '../widgets/no_connection_card.dart';
import '../widgets/onboarding_dots.dart';
import '../widgets/product_card.dart';
import '../widgets/search_field.dart';
import '../widgets/section_header.dart';

// Tab 1: Home. All data comes from CatalogController (Firestore).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int bannerIndex = 0;

  String greeting() {
    int hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void addToCart(Product product) {
    context.read<CartController>().add(product);
    AppSnackbar.success(context, '${product.name} added to cart');
  }

  void openProduct(Product product) {
    Navigator.pushNamed(context, AppRoutes.productDetail, arguments: product);
  }

  void openCategory(ProductCategory category) {
    Navigator.pushNamed(context, AppRoutes.categoryProducts, arguments: category);
  }

  @override
  Widget build(BuildContext context) {
    CatalogController catalog = context.watch<CatalogController>();

    Widget body;
    if (catalog.isLoading) {
      // 1. loading -> grey shining boxes
      body = const HomeShimmer();
    } else if (catalog.hasError) {
      // 2. no internet or Firestore error
      body = Padding(
        padding: const EdgeInsets.all(20),
        child: Align(
          alignment: Alignment.topCenter,
          child: NoConnectionCard(onRetry: catalog.retry),
        ),
      );
    } else if (catalog.products.isEmpty && catalog.categories.isEmpty) {
      // 3. Firestore has no products yet
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(AppAssets.cart, width: 44, color: AppColors.primary),
              const SizedBox(height: 14),
              const Text('No products yet', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text(
                'The shop catalog is empty. Products added in Firestore appear here automatically.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
            ],
          ),
        ),
      );
    } else {
      // 4. the home page
      body = homeContent(catalog);
    }

    return Scaffold(body: SafeArea(child: body));
  }

  Widget homeContent(CatalogController catalog) {
    UserModel? user = context.watch<AuthController>().user;
    Address? address = context.watch<AddressController>().defaultAddress;
    List<HeroBanner> banners = catalog.banners;
    if (bannerIndex >= banners.length) bannerIndex = 0;

    String name = user == null ? 'there' : user.firstName();
    String addressText = address == null ? 'Add delivery address' : '${address.area}, ${address.city}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        // ---- top bar: greeting + address, bell, profile circle ----
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.addresses);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${greeting()}, $name', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Image.asset(AppAssets.pinFilled, width: 14, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            addressText,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Image.asset(AppAssets.chevronDown, width: 14),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            InkWell(
              onTap: () {
                AppSnackbar.info(context, 'You have no new notifications');
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                // Stack: red dot on top of the bell
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(AppAssets.bell, width: 20),
                    Positioned(
                      right: 11,
                      top: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: () {
                context.read<NavController>().setIndex(4); // Profile tab
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    Formatters.initials(user == null ? '' : user.name),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primary),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // ---- search box + filter button (both open the Search screen) ----
        Row(
          children: [
            Expanded(
              child: SearchField(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.search);
                },
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.search);
              },
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(child: Image.asset(AppAssets.filter, width: 20, color: Colors.white)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ---- banners (swipe) ----
        if (banners.isNotEmpty)
          SizedBox(
            height: 172,
            child: PageView.builder(
              itemCount: banners.length,
              onPageChanged: (index) {
                setState(() {
                  bannerIndex = index;
                });
              },
              itemBuilder: (context, index) {
                HeroBanner banner = banners[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: HeroBannerCard(
                    banner: banner,
                    onTap: () {
                      ProductCategory? category = catalog.categoryById(banner.categoryId);
                      if (category != null) openCategory(category);
                    },
                  ),
                );
              },
            ),
          ),
        if (banners.isNotEmpty) const SizedBox(height: 10),
        if (banners.isNotEmpty) OnboardingDots(count: banners.length, current: bannerIndex),
        if (banners.isNotEmpty) const SizedBox(height: 14),

        // ---- two info chips ----
        Row(
          children: [
            infoChip(AppAssets.clock, '30 min delivery'),
            const SizedBox(width: 10),
            infoChip(AppAssets.shield, 'Freshness promise'),
          ],
        ),
        const SizedBox(height: 22),

        // ---- categories ----
        SectionHeader(
          title: 'Shop by category',
          actionText: 'See all',
          onAction: () {
            context.read<NavController>().setIndex(1);
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 98,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: catalog.categories.length,
            itemBuilder: (context, index) {
              ProductCategory category = catalog.categories[index];
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: CategoryChipTile(
                  category: category,
                  onTap: () {
                    openCategory(category);
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 22),

        // ---- flash deals with the timer ----
        SectionHeader(
          title: 'Flash deals',
          actionText: 'See all',
          onAction: () {
            Navigator.pushNamed(context, AppRoutes.offers);
          },
          trailing: CountdownBuilder(
            builder: (timeText) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.orangeLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(AppAssets.clock, width: 12, color: AppColors.orange),
                    const SizedBox(width: 4),
                    Text(
                      timeText,
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.orange),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 236,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: catalog.flashDeals.length,
            itemBuilder: (context, index) {
              Product product = catalog.flashDeals[index];
              return Container(
                width: 160,
                margin: const EdgeInsets.only(right: 12, bottom: 6),
                child: ProductCard(
                  product: product,
                  onTap: () {
                    openProduct(product);
                  },
                  onAdd: () {
                    addToCart(product);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget infoChip(String icon, String text) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
            child: Center(child: Image.asset(icon, width: 13, color: AppColors.primary)),
          ),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
