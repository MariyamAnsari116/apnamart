import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../models/product_filter.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../components/custom_buttons.dart';
import 'app_switch.dart';

// Bottom sheet "Filter & sort".
// When the user taps "Show products", the sheet closes and sends back
// a new ProductFilter with the chosen values.
class FilterSortSheet extends StatefulWidget {
  final List<Product> products; // all products of the category
  final List<String> allSubCategories;
  final ProductFilter filter; // the values chosen before

  const FilterSortSheet({
    super.key,
    required this.products,
    required this.allSubCategories,
    required this.filter,
  });

  @override
  State<FilterSortSheet> createState() => _FilterSortSheetState();
}

class _FilterSortSheetState extends State<FilterSortSheet> {
  
  String sortBy = 'Popular';
  List<String> selectedSubs = [];
  bool onlyInStock = false;
  double highestPrice = 100; // right end of the price slider
  RangeValues priceRange = const RangeValues(0, 100);

  @override
  void initState() {
    super.initState();

    // the slider goes from 0 to the highest price (rounded up to 50)
    int highest = 0;
    for (Product product in widget.products) {
      if (product.price > highest) {
        highest = product.price;
      }
    }
    highestPrice = ((highest / 50).ceil() * 50).toDouble();
    if (highestPrice < 100) {
      highestPrice = 100;
    }

    // start with the values the screen gave us
    sortBy = widget.filter.sortBy;
    selectedSubs = List.from(widget.filter.subCategories);
    onlyInStock = widget.filter.onlyInStock;
    double end = widget.filter.maxPrice > highestPrice ? highestPrice : widget.filter.maxPrice;
    priceRange = RangeValues(widget.filter.minPrice, end);
  }

  void reset() {
    setState(() {
      sortBy = 'Popular';
      selectedSubs = [];
      onlyInStock = false;
      priceRange = RangeValues(0, highestPrice);
    });
  }

  // how many products match right now (for the button text)
  int countProducts() {
    return makeFilter().apply(widget.products).length;
  }

  // put the chosen values in a ProductFilter object
  ProductFilter makeFilter() {
    ProductFilter filter = ProductFilter();
    filter.sortBy = sortBy;
    filter.subCategories = selectedSubs;
    filter.minPrice = priceRange.start;
    filter.maxPrice = priceRange.end;
    filter.onlyInStock = onlyInStock;
    return filter;
  }

  // how many products are in one sub category
  int countInSub(String sub) {
    int count = 0;
    for (Product product in widget.products) {
      if (product.subCategory == sub) {
        count++;
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.86,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          // small grey handle on top
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(color: AppColors.dotGrey, borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
            child: Row(
              children: [
                const Text('Filter & sort', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Image.asset(AppAssets.close, width: 20),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              children: [
                // ---- sort ----
                const Text('Sort by', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (String option in ProductFilter.sortOptions)
                      InkWell(
                        onTap: () {
                          setState(() {
                            sortBy = option;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(
                            color: sortBy == option ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: sortBy == option ? AppColors.primary : AppColors.border),
                          ),
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: sortBy == option ? Colors.white : AppColors.textDark,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 22),

                // ---- sub categories (checkboxes) ----
                const Text('Category', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                for (String sub in widget.allSubCategories)
                  InkWell(
                    onTap: () {
                      setState(() {
                        if (selectedSubs.contains(sub)) {
                          selectedSubs.remove(sub);
                        } else {
                          selectedSubs.add(sub);
                        }
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: selectedSubs.contains(sub) ? AppColors.primary : Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: selectedSubs.contains(sub) ? AppColors.primary : AppColors.dotGrey,
                                width: 1.4,
                              ),
                            ),
                            child: selectedSubs.contains(sub)
                                ? Center(child: Image.asset(AppAssets.check, width: 12, color: Colors.white))
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(sub, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          ),
                          Text('${countInSub(sub)}', style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 18),

                // ---- price range ----
                Row(
                  children: [
                    const Text('Price range', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    const Spacer(),
                    Text(
                      '${Formatters.money(priceRange.start.round())} - ${Formatters.money(priceRange.end.round())}',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ],
                ),
                RangeSlider(
                  values: priceRange,
                  min: 0,
                  max: highestPrice,
                  divisions: (highestPrice / 10).round(),
                  activeColor: AppColors.primary,
                  inactiveColor: const Color(0xFFDDD9CC),
                  onChanged: (values) {
                    setState(() {
                      priceRange = values;
                    });
                  },
                ),
                const SizedBox(height: 6),

                // ---- in stock ----
                Row(
                  children: [
                    const Text('In stock only', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    const Spacer(),
                    AppSwitch(
                      value: onlyInStock,
                      onChanged: (value) {
                        setState(() {
                          onlyInStock = value;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ---- bottom buttons ----
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  SizedBox(
                    width: 92,
                    child: CustomButton(
                      label: 'Reset',
                      color: Colors.white,
                      textColor: AppColors.textDark,
                      borderColor: AppColors.border,
                      onPressed: reset,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      label: 'Show ${countProducts()} products',
                      onPressed: () {
                        // close the sheet and send the chosen values back
                        Navigator.pop(context, makeFilter());
                      },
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
}
