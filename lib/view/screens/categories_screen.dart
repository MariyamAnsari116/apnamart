import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/catalog_controller.dart';
import '../../models/product_category.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../widgets/category_tile.dart';
import '../widgets/search_field.dart';

// Tab 2: all categories in a grid (2 in each row)
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    CatalogController catalog = context.watch<CatalogController>();

    Widget content;
    if (catalog.isLoading) {
      content = const Center(child: CircularProgressIndicator(color: AppColors.primary));
    } else if (catalog.hasError) {
      content = const Center(
        child: Text('Something went wrong. Please check your internet.', style: TextStyle(color: AppColors.textGrey)),
      );
    } else if (catalog.categories.isEmpty) {
      content = const Center(child: Text('No categories yet'));
    } else {
      content = GridView.builder(
        padding: const EdgeInsets.only(bottom: 20),
        itemCount: catalog.categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (context, index) {
          ProductCategory category = catalog.categories[index];
          return CategoryGridTile(
            category: category,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.categoryProducts, arguments: category);
            },
          );
        },
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Categories', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              SearchField(
                hint: 'Search products',
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.search);
                },
              ),
              const SizedBox(height: 16),
              Expanded(child: content),
            ],
          ),
        ),
      ),
    );
  }
}
