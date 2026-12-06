import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/catalog_controller.dart';
import '../../controllers/nav_controller.dart';
import '../../data/dummy_data.dart';
import '../../models/product.dart';
import '../../models/product_category.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../components/custom_buttons.dart';
import '../widgets/app_icon.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/onboarding_dots.dart';
import '../widgets/product_card.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/round_icon_button.dart';

// Full details of one product: picture, price, pack size, tabs and add to cart
class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late PackSize selectedPack;
  int imageIndex = 0; // which picture of the slider is showing
  int quantity = 1;
  int selectedTab = 0; // 0 = Details, 1 = Nutrition, 2 = Reviews
  bool isFavourite = false;

  @override
  void initState() {
    super.initState();
    selectedPack = widget.product.defaultPack();
  }

  void addToCart(Product product) {
    // the CartController saves the cart in Firestore
    context.read<CartController>().add(product, pack: selectedPack, quantity: quantity);
    AppSnackbar.success(context, '${product.name} added to cart');
  }

  // open the main screen on the Cart tab
  void openCart() {
    context.read<NavController>().setIndex(2);
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    CatalogController catalog = context.watch<CatalogController>();
    int cartCount = context.watch<CartController>().lineCount;

    // take the newest data of this product from Firestore (price or stock may change)
    Product product = catalog.productById(widget.product.id) ?? widget.product;
    ProductCategory? category = catalog.categoryById(product.categoryId);
    String categoryName = category == null ? '' : category.name;
    List<Product> related = catalog.related(product);

    bool inStock = product.inStock();
    int price = product.priceFor(selectedPack);
    int oldPrice = (product.oldPrice * selectedPack.multiplier).round();

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // big picture with buttons on top (Stack)
                Container(
                  height: 270,
                  color: product.tint,
                  child: Stack(
                    children: [
                      // picture slider (3 pages)
                      PageView.builder(
                        itemCount: 3,
                        onPageChanged: (index) {
                          setState(() {
                            imageIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 50, bottom: 20),
                            child: Center(child: AppImage(product.image, size: 150 - index * 12.0)),
                          );
                        },
                      ),
                      // dots of the slider
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 14,
                        child: OnboardingDots(count: 3, current: imageIndex),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Row(
                            children: [
                              RoundIconButton(
                                icon: AppAssets.back,
                                onTap: () {
                                  Navigator.pop(context);
                                },
                              ),
                              const Spacer(),
                              RoundIconButton(
                                icon: isFavourite ? AppAssets.heartFilled : AppAssets.heart,
                                iconColor: isFavourite ? AppColors.error : AppColors.textDark,
                                onTap: () {
                                  setState(() {
                                    isFavourite = !isFavourite;
                                  });
                                },
                              ),
                              const SizedBox(width: 10),
                              // cart button with the number of items
                              RoundIconButton(icon: AppAssets.cart, badgeCount: cartCount, onTap: openCart),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // name, rating and price
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  categoryName.toUpperCase(),
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.primary),
                                ),
                                const SizedBox(height: 4),
                                Text(product.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Image.asset(AppAssets.star, width: 13),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${product.rating} (${product.reviews} reviews)',
                                      style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(Formatters.money(price), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                              if (oldPrice > price)
                                Text(
                                  Formatters.money(oldPrice),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textGrey,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // small colored tags
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          inStock
                              ? tag('In stock', AppColors.successLight, AppColors.primary)
                              : tag('Out of stock', AppColors.redLight, AppColors.error),
                          if (product.discountPercent() > 0)
                            tag('${product.discountPercent()}% off today', AppColors.orangeLight, AppColors.orange),
                          tag('Delivery in 30 min', AppColors.blueLight, AppColors.blueText),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // pack sizes
                      const Text('Pack size', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (PackSize pack in product.packs)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: packBox(pack),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // 3 tabs
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDEADD),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            tabButton(0, 'Details'),
                            tabButton(1, 'Nutrition'),
                            tabButton(2, 'Reviews'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      tabContent(product),
                      const SizedBox(height: 22),

                      // other products of the same category
                      const Text('You may also like', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 226,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: related.length,
                          itemBuilder: (context, index) {
                            Product item = related[index];
                            return Container(
                              width: 150,
                              margin: const EdgeInsets.only(right: 12, bottom: 6),
                              child: ProductCard(
                                product: item,
                                onTap: () {
                                  Navigator.pushReplacementNamed(context, AppRoutes.productDetail, arguments: item);
                                },
                                onAdd: () {
                                  context.read<CartController>().add(item);
                                  AppSnackbar.success(context, '${item.name} added to cart');
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // bottom bar: quantity and add to cart button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  QuantityStepper(
                    quantity: quantity,
                    onMinus: () {
                      if (quantity > 1) {
                        setState(() {
                          quantity--;
                        });
                      }
                    },
                    onPlus: () {
                      setState(() {
                        quantity++;
                      });
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      label: inStock ? 'Add to cart · ${Formatters.money(price * quantity)}' : 'Out of stock',
                      color: inStock ? AppColors.primary : AppColors.hint,
                      onPressed: inStock
                          ? () {
                              addToCart(product);
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget tag(String text, Color background, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(10)),
      child: Text(text, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
    );
  }

  Widget packBox(PackSize pack) {
    bool isSelected = pack.label == selectedPack.label;
    return InkWell(
      onTap: () {
        setState(() {
          selectedPack = pack;
        });
      },
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.successLight : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 1.4 : 1.1),
        ),
        child: Text(
          pack.label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isSelected ? AppColors.primary : AppColors.textDark,
          ),
        ),
      ),
    );
  }

  Widget tabButton(int index, String text) {
    bool isSelected = index == selectedTab;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
        },
        child: Container(
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: isSelected ? AppColors.textDark : AppColors.textGrey,
            ),
          ),
        ),
      ),
    );
  }

  // what is shown under the tabs
  Widget tabContent(Product product) {
    // Details tab
    if (selectedTab == 0) {
      return Text(
        product.description,
        style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey, height: 1.5),
      );
    }

    // Nutrition tab
    if (selectedTab == 1) {
      return Column(
        children: [
          for (String key in product.nutrition.keys)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(child: Text(key, style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey))),
                  Text(
                    product.nutrition[key].toString(),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Per 100 g', style: TextStyle(fontSize: 10.5, color: AppColors.hint)),
          ),
        ],
      );
    }

    // Reviews tab
    return Column(
      children: [
        for (Map<String, String> review in DummyData.reviews)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      Formatters.initials(review['name']!),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(review['name']!, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                          const SizedBox(width: 8),
                          Image.asset(AppAssets.star, width: 11),
                          const SizedBox(width: 2),
                          Text(review['stars']!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        review['text']!,
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
