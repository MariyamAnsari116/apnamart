import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/coupon.dart';
import '../models/product.dart';
import '../services/cart_service.dart';
import '../services/catalog_service.dart';
import '../utils/app_constants.dart';
import 'catalog_controller.dart';

// Holds the cart of the logged in user and calculates the bill.
// The cart is saved in Firestore (carts/{userId}) after every change.
class CartController extends ChangeNotifier {
  CatalogController catalog; // to find the product (name, picture, price) of each item
  CartService cartService = CartService();
  CatalogService catalogService = CatalogService();

  CartController(this.catalog) {
    // when prices in the shop change, the cart bill changes too
    catalog.addListener(notifyListeners);
  }

  String? userId;
  List<CartItem> items = [];
  String? couponCode;
  bool isLoading = false;

  // ---------- load and save ----------

  // called by SessionBinder after login (userId) or logout (null)
  Future<void> attachUser(String? newUserId) async {
    userId = newUserId;
    items = [];
    couponCode = null;
    if (newUserId == null) {
      notifyListeners();
      return;
    }
    isLoading = true;
    notifyListeners();
    try {
      StoredCart cart = await cartService.loadCart(newUserId);
      items = cart.items;
      couponCode = cart.couponCode;
    } catch (e) {
      // no internet: start with an empty cart
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> save() async {
    if (userId == null) return;
    try {
      await cartService.saveCart(userId!, items, couponCode);
    } catch (e) {
      // will be saved again at the next change
    }
  }

  // ---------- items ----------

  Product? productOf(CartItem item) {
    return catalog.productById(item.productId);
  }

  // items whose product and pack still exist in the shop
  List<CartItem> get visibleItems {
    List<CartItem> list = [];
    for (CartItem item in items) {
      Product? product = productOf(item);
      if (product != null && product.packByLabel(item.packLabel) != null) {
        list.add(item);
      }
    }
    return list;
  }

  // newest price of one item (from Firestore)
  int unitPrice(CartItem item) {
    Product? product = productOf(item);
    if (product == null) return 0;
    PackSize? pack = product.packByLabel(item.packLabel);
    if (pack == null) return 0;
    return product.priceFor(pack);
  }

  int get lineCount => visibleItems.length; // number shown on the cart icon

  int get itemCount {
    int count = 0;
    for (CartItem item in visibleItems) {
      count = count + item.quantity;
    }
    return count;
  }

  void add(Product product, {PackSize? pack, int quantity = 1}) {
    if (userId == null || !product.inStock()) return;
    if (pack == null) {
      pack = product.defaultPack(); // no pack chosen -> normal pack
    }

    // same product and pack already in the cart -> increase quantity
    for (CartItem item in items) {
      if (item.productId == product.id && item.packLabel == pack.label) {
        item.quantity = item.quantity + quantity;
        notifyListeners();
        save();
        return;
      }
    }
    items.add(CartItem(productId: product.id, packLabel: pack.label, quantity: quantity));
    notifyListeners();
    save();
  }

  void setQuantity(CartItem item, int quantity) {
    if (quantity <= 0) {
      remove(item);
      return;
    }
    item.quantity = quantity;
    notifyListeners();
    save();
  }

  void remove(CartItem item) {
    items.remove(item);
    notifyListeners();
    save();
  }

  // ---------- bill ----------

  int get subtotal {
    int total = 0;
    for (CartItem item in visibleItems) {
      total = total + unitPrice(item) * item.quantity;
    }
    return total;
  }

  // the applied coupon, only if it still works for this cart
  Coupon? get coupon {
    if (couponCode == null) return null;
    Coupon? found = catalog.couponByCode(couponCode!);
    if (found == null || found.isExpired() || subtotal < found.minSubtotal) return null;
    return found;
  }

  int get discount {
    if (coupon == null) return 0;
    return coupon!.discountFor(subtotal);
  }

  bool get isFreeDelivery {
    if (subtotal >= AppConstants.freeDeliveryThreshold) return true;
    return coupon != null && coupon!.type == 'freeDelivery';
  }

  int get deliveryFee => isFreeDelivery ? 0 : AppConstants.deliveryFee;

  int get total => subtotal - discount + deliveryFee;

  int get remainingForFreeDelivery {
    int left = AppConstants.freeDeliveryThreshold - subtotal;
    return left < 0 ? 0 : left;
  }

  // 0.0 to 1.0 for the green progress bar
  double get freeDeliveryProgress {
    if (isFreeDelivery) return 1;
    return subtotal / AppConstants.freeDeliveryThreshold;
  }

  // ---------- coupon ----------

  // returns null when the coupon is applied, or an error message
  Future<String?> applyCoupon(String code) async {
    if (userId == null) return 'Please log in first.';
    try {
      Coupon? found = await catalogService.fetchCoupon(code);
      if (found == null) {
        return 'This coupon code is not valid.';
      }
      bool used = false;
      if (found.oneTimePerUser) {
        used = await catalogService.hasUsedCoupon(userId!, found.code);
      }
      String? problem = found.check(subtotal, used);
      if (problem != null) {
        return problem;
      }
      couponCode = found.code;
      notifyListeners();
      save();
      return null;
    } catch (e) {
      return 'Could not check the coupon. Please check your internet.';
    }
  }

  void removeCoupon() {
    couponCode = null;
    notifyListeners();
    save();
  }

  // after an order the transaction already emptied the cart in Firestore
  void clearAfterOrder() {
    items = [];
    couponCode = null;
    notifyListeners();
  }
}
