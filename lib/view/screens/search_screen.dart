import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/catalog_controller.dart';
import '../../controllers/product_search_controller.dart';
import '../../data/dummy_data.dart';
import '../../models/product.dart';
import '../../models/product_category.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../components/custom_buttons.dart';
import '../widgets/app_icon.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/product_card.dart';
import '../widgets/product_row_tile.dart';
import '../widgets/search_field.dart';

// Search products by name.
// Recent searches are saved on the phone (ProductSearchController + SharedPreferences).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  TextEditingController searchController = TextEditingController();

  // put a word in the search box
  void searchFor(String text) {
    setState(() {
      searchController.text = text;
    });
    context.read<ProductSearchController>().addRecent(text);
  }

  void addToCart(Product product) {
    if (!product.inStock()) return;
    context.read<CartController>().add(product);
    AppSnackbar.success(context, '${product.name} added to cart');
  }

  void openProduct(Product product) {
    context.read<ProductSearchController>().addRecent(searchController.text);
    Navigator.pushNamed(context, AppRoutes.productDetail, arguments: product);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    CatalogController catalog = context.watch<CatalogController>();
    ProductSearchController search = context.watch<ProductSearchController>();
    String query = searchController.text.trim();

    Widget content;
    if (query.isEmpty) {
      content = emptySearchView(catalog, search);
    } else {
      List<Product> results = search.search(query, catalog.products);
      if (results.isEmpty) {
        content = noResultsView(catalog);
      } else {
        content = ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          itemCount: results.length,
          itemBuilder: (context, index) {
            Product product = results[index];
            return ProductRowTile(
              product: product,
              onTap: () {
                openProduct(product);
              },
              onAdd: () {
                addToCart(product);
              },
            );
          },
        );
      }
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // back button + search box
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 20, 8),
              child: Row(
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 4),
                  Expanded(
                    child: SearchField(
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {}); // build again with the new text
                      },
                      onSubmitted: (value) {
                        context.read<ProductSearchController>().addRecent(value);
                      },
                      onClear: () {
                        setState(() {
                          searchController.clear();
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  // shown when nothing is typed: recent searches, trending, categories
  Widget emptySearchView(CatalogController catalog, ProductSearchController search) {
    List<ProductCategory> categories = catalog.categories;
    int categoryCount = categories.length > 3 ? 3 : categories.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        if (search.recentSearches.isNotEmpty) ...[
          Row(
            children: [
              const Text('Recent searches', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              const Spacer(),
              InkWell(
                onTap: search.clearRecent,
                child: const Text(
                  'Clear all',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (String text in search.recentSearches)
                InkWell(
                  onTap: () {
                    searchFor(text);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(AppAssets.clock, width: 13, color: AppColors.textGrey),
                        const SizedBox(width: 6),
                        Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
        ],

        const Text('Trending near you', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              for (int i = 0; i < DummyData.trending.length; i++)
                InkWell(
                  onTap: () {
                    searchFor(DummyData.trending[i]);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      border: i == DummyData.trending.length - 1
                          ? null
                          : const Border(bottom: BorderSide(color: AppColors.divider)),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                        Expanded(
                          child: Text(
                            DummyData.trending[i],
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          DummyData.trendingCategory[i],
                          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // first 3 categories from Firestore
        const Text('Browse categories', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categoryCount,
            itemBuilder: (context, index) {
              ProductCategory category = categories[index];
              return InkWell(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.categoryProducts, arguments: category);
                },
                child: Container(
                  width: 110,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: category.tint,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(18),
                              topRight: Radius.circular(18),
                            ),
                          ),
                          child: Center(child: AppImage(category.image, size: 50)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // shown when no product is found
  Widget noResultsView(CatalogController catalog) {
    // the 2 most popular products
    List<Product> popular = catalog.popular;
    if (popular.length > 2) {
      popular = popular.sublist(0, 2);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Center(
          child: Container(
            width: 104,
            height: 104,
            decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
            child: Center(child: Image.asset(AppAssets.searchX, width: 44, color: AppColors.primary)),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'No results for "${searchController.text}"',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Check the spelling or try a more general word such as "fruit".',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppColors.textGrey),
        ),
        const SizedBox(height: 24),
        const Text('Try these instead', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (String text in DummyData.suggestions)
              InkWell(
                onTap: () {
                  searchFor(text);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Popular right now', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true, // grid inside a ListView
          physics: const NeverScrollableScrollPhysics(),
          itemCount: popular.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) {
            return ProductCard(
              product: popular[index],
              onTap: () {
                openProduct(popular[index]);
              },
              onAdd: () {
                addToCart(popular[index]);
              },
            );
          },
        ),
      ],
    );
  }
}
