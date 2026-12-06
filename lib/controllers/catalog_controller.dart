import 'dart:async';
import 'package:flutter/material.dart';
import '../models/coupon.dart';
import '../models/hero_banner.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../services/catalog_service.dart';

// Holds the shop data from Firestore: products, categories, banners, coupons.
class CatalogController extends ChangeNotifier {
  CatalogService service = CatalogService();

  List<Product> products = [];
  List<ProductCategory> categories = [];
  List<HeroBanner> allBanners = [];
  List<Coupon> coupons = [];

  bool isLoading = true;
  bool hasError = false;
  bool started = false;

  // Firestore listeners (so we can stop them for "Retry")
  List<StreamSubscription> listeners = [];

  // start listening to Firestore (called once in main.dart)
  void loadHome() {
    if (started) return;
    started = true;

    listeners.add(service.watchProducts().listen((data) {
      products = data;
      isLoading = false;
      countItems();
      notifyListeners();
    }, onError: (error) {
      isLoading = false;
      hasError = true;
      notifyListeners();
    }));

    listeners.add(service.watchCategories().listen((data) {
      categories = data;
      countItems();
      notifyListeners();
    }, onError: (error) {}));

    listeners.add(service.watchBanners().listen((data) {
      allBanners = data;
      notifyListeners();
    }, onError: (error) {}));

    listeners.add(service.watchCoupons().listen((data) {
      coupons = data;
      notifyListeners();
    }, onError: (error) {}));
  }

  // "Retry" button: stop the listeners and start again
  void retry() {
    for (StreamSubscription listener in listeners) {
      listener.cancel();
    }
    listeners = [];
    started = false;
    isLoading = true;
    hasError = false;
    notifyListeners();
    loadHome();
  }

  // count how many products each category has
  void countItems() {
    for (ProductCategory category in categories) {
      category.itemCount = productsOf(category.id).length;
    }
  }

  // banners that are showing today (between start and end date)
  List<HeroBanner> get banners {
    List<HeroBanner> list = [];
    for (HeroBanner banner in allBanners) {
      if (banner.isLive()) {
        list.add(banner);
      }
    }
    return list;
  }

  // products with an old price = on sale
  List<Product> get flashDeals {
    List<Product> list = [];
    for (Product product in products) {
      if (product.oldPrice > product.price) {
        list.add(product);
      }
    }
    return list;
  }

  // the most reviewed products first
  List<Product> get popular {
    List<Product> list = List.from(products);
    list.sort((a, b) => b.reviews.compareTo(a.reviews));
    return list;
  }

  // the product marked in Firestore, or the first product on sale
  Product? get dealOfTheDay {
    for (Product product in products) {
      if (product.isDealOfTheDay) return product;
    }
    if (flashDeals.isNotEmpty) return flashDeals[0];
    return null;
  }

  Product? productById(String id) {
    for (Product product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  ProductCategory? categoryById(String id) {
    for (ProductCategory category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  Coupon? couponByCode(String code) {
    for (Coupon coupon in coupons) {
      if (coupon.code == code) return coupon;
    }
    return null;
  }

  List<Product> productsOf(String categoryId) {
    List<Product> list = [];
    for (Product product in products) {
      if (product.categoryId == categoryId) list.add(product);
    }
    return list;
  }

  // other products of the same category
  List<Product> related(Product product) {
    List<Product> list = [];
    for (Product other in productsOf(product.categoryId)) {
      if (other.id != product.id) list.add(other);
    }
    return list;
  }
}
