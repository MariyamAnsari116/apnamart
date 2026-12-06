import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/catalog_controller.dart';
import '../../models/product.dart';
import '../../models/product_category.dart';
import '../../models/product_filter.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../components/custom_buttons.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/filter_sort_sheet.dart';
import '../widgets/product_card.dart';

// All products of one category, with sub category chips and "Filter & sort"
class CategoryProductsScreen extends StatefulWidget {
  final ProductCategory category;

  const CategoryProductsScreen({super.key, required this.category});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  String selectedChip = 'All';
  ProductFilter filter = ProductFilter(); // values of the Filter & sort sheet

  // open the sheet and wait for the new filter
  Future<void> openFilterSheet(List<Product> categoryProducts) async {
    ProductFilter? result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true, // the sheet can be tall
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FilterSortSheet(
          products: categoryProducts,
          allSubCategories: widget.category.subCategories,
          filter: filter,
        );
      },
    );
    // null = the sheet was closed without "Show"
    if (result != null) {
      setState(() {
        filter = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    CatalogController catalog = context.watch<CatalogController>();
    List<Product> categoryProducts = catalog.productsOf(widget.category.id);

    // 1. chip filter
    List<Product> chipProducts = [];
    for (Product product in categoryProducts) {
      if (selectedChip == 'All' || product.subCategory == selectedChip) {
        chipProducts.add(product);
      }
    }
    // 2. Filter & sort values
    List<Product> products = filter.apply(chipProducts);

    List<String> chips = ['All'];
    chips.addAll(widget.category.subCategories);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 20, 0),
              child: Row(
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(widget.category.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.search);
                    },
                    child: Image.asset(AppAssets.search, width: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // sub category chips
            SizedBox(
              height: 36,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: chips.length,
                itemBuilder: (context, index) {
                  bool isSelected = chips[index] == selectedChip;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        selectedChip = chips[index];
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                      ),
                      child: Text(
                        chips[index],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : AppColors.textDark,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // count and filter button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  Text('${products.length} products', style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
                  const Spacer(),
                  InkWell(
                    onTap: () {
                      openFilterSheet(categoryProducts);
                    },
                    child: Row(
                      children: [
                        Image.asset(AppAssets.filter, width: 14, color: AppColors.primary),
                        const SizedBox(width: 5),
                        const Text(
                          'Filter & sort',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // products grid
            Expanded(
              child: products.isEmpty
                  ? Center(
                      child: Text(
                        categoryProducts.isEmpty ? 'No products in this category yet' : 'No products match your filters',
                        style: const TextStyle(color: AppColors.textGrey),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: products.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.68,
                      ),
                      itemBuilder: (context, index) {
                        Product product = products[index];
                        return ProductCard(
                          product: product,
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.productDetail, arguments: product);
                          },
                          onAdd: () {
                            context.read<CartController>().add(product);
                            AppSnackbar.success(context, '${product.name} added to cart');
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
