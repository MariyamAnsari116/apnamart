import 'dart:async';
import 'package:flutter/material.dart';
import '../models/address.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/user_model.dart';
import '../services/order_service.dart';

// Holds the orders of the logged in user (live from Firestore) and places new orders.
class OrderController extends ChangeNotifier {
  OrderService service = OrderService();

  String? userId;
  List<AppOrder> orders = [];
  bool isPlacing = false;
  StreamSubscription? listener;

  void attachUser(String? newUserId) {
    listener?.cancel();
    userId = newUserId;
    orders = [];
    notifyListeners();
    if (newUserId == null) return;

    listener = service.watchOrders(newUserId).listen((data) {
      orders = data;
      notifyListeners();
    }, onError: (error) {});
  }

  AppOrder? byId(String id) {
    for (AppOrder order in orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  // returns the new order id. Throws an Exception with a message if it fails.
  Future<String> placeOrder({
    required UserModel user,
    required List<CartItem> cartItems,
    required Address address,
    required String? couponCode,
    required String deliverySlot,
  }) async {
    isPlacing = true;
    notifyListeners();
    try {
      String orderId = await service.placeOrder(
        user: user,
        cartItems: cartItems,
        address: address,
        couponCode: couponCode,
        deliverySlot: deliverySlot,
      );
      isPlacing = false;
      notifyListeners();
      return orderId;
    } catch (e) {
      isPlacing = false;
      notifyListeners();
      rethrow; // send the error to the Checkout screen
    }
  }
}
