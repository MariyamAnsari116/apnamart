import 'product.dart';

// The choices of the "Filter & sort" sheet, and the code that uses them.
class ProductFilter {
  static List<String> sortOptions = ['Popular', 'Price: low to high', 'Price: high to low', 'Newest'];

  // the chosen values (start values = no filter)
  String sortBy = 'Popular';
  List<String> subCategories = []; // empty = all sub categories
  double minPrice = 0;
  double maxPrice = 999999; // no limit
  bool onlyInStock = false;

  // filter and sort a list of products
  List<Product> apply(List<Product> products) {
    List<Product> result = [];
    for (Product product in products) {
      if (subCategories.isNotEmpty && !subCategories.contains(product.subCategory)) continue;
      if (onlyInStock && !product.inStock()) continue;
      if (product.price < minPrice || product.price > maxPrice) continue;
      result.add(product);
    }

    if (sortBy == 'Price: low to high') {
      result.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortBy == 'Price: high to low') {
      result.sort((a, b) => b.price.compareTo(a.price));
    } else if (sortBy == 'Newest') {
      // products with the "New" badge first
      result.sort((a, b) {
        int aNew = a.badge == 'New' ? 0 : 1;
        int bNew = b.badge == 'New' ? 0 : 1;
        return aNew.compareTo(bNew);
      });
    } else {
      // Popular = rating x number of reviews
      result.sort((a, b) => (b.rating * b.reviews).compareTo(a.rating * a.reviews));
    }
    return result;
  }
}
