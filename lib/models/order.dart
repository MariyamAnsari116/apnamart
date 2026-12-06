import 'package:flutter/material.dart';
import '../utils/firestore_parse.dart';

// One product inside an order. The name and price are copied when the
// order is placed, so an old order always shows the old price.
class OrderItem {
  String productId;
  String name;
  String packLabel;
  int quantity;
  int unitPrice;
  String image;
  Color tint;

  OrderItem({
    required this.productId,
    required this.name,
    required this.packLabel,
    required this.quantity,
    required this.unitPrice,
    required this.image,
    required this.tint,
  });

  factory OrderItem.fromMap(Map<String, dynamic> data) {
    return OrderItem(
      productId: FsParse.toStr(data['productId']),
      name: FsParse.toStr(data['name']),
      packLabel: FsParse.toStr(data['packLabel']),
      quantity: FsParse.toInt(data['quantity'], 1),
      unitPrice: FsParse.toInt(data['unitPrice']),
      image: FsParse.toStr(data['image']),
      tint: FsParse.toColor(data['tint']),
    );
  }

  int total() {
    return unitPrice * quantity;
  }
}

// One order. Comes from the "orders" collection.
// status is one of: inProgress, onTheWay, delivered, cancelled
class AppOrder {
  String id;
  String number;
  String status;
  DateTime createdAt;
  List<OrderItem> items;
  int subtotal;
  int discount;
  int deliveryFee;
  int total;
  String couponCode;
  String paymentMethod;
  String deliverySlot;
  String addressLabel;
  String addressText;

  AppOrder({
    required this.id,
    required this.number,
    required this.status,
    required this.createdAt,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.total,
    required this.couponCode,
    required this.paymentMethod,
    required this.deliverySlot,
    required this.addressLabel,
    required this.addressText,
  });

  factory AppOrder.fromFirestore(String id, Map<String, dynamic> data) {
    List<OrderItem> itemList = [];
    if (data['items'] is List) {
      for (var item in data['items']) {
        itemList.add(OrderItem.fromMap(Map<String, dynamic>.from(item)));
      }
    }

    // the address is a small map inside the order
    String label = '';
    String text = '';
    if (data['deliveryAddress'] is Map) {
      label = FsParse.toStr(data['deliveryAddress']['label']);
      text = FsParse.toStr(data['deliveryAddress']['text']);
    }

    return AppOrder(
      id: id,
      number: FsParse.toStr(data['number']),
      status: FsParse.toStr(data['status'], 'inProgress'),
      // createdAt can be empty for a moment just after placing the order
      createdAt: FsParse.toDate(data['createdAt']) ?? DateTime.now(),
      items: itemList,
      subtotal: FsParse.toInt(data['subtotal']),
      discount: FsParse.toInt(data['discount']),
      deliveryFee: FsParse.toInt(data['deliveryFee']),
      total: FsParse.toInt(data['total']),
      couponCode: FsParse.toStr(data['couponCode']),
      paymentMethod: FsParse.toStr(data['paymentMethod'], 'Cash on Delivery'),
      deliverySlot: FsParse.toStr(data['deliverySlot']),
      addressLabel: label,
      addressText: text,
    );
  }

  // Example: "#AM-10482"
  String code() {
    return '#AM-$number';
  }

  // total number of items. Example: 2 tomatoes + 1 milk = 3
  int itemCount() {
    int count = 0;
    for (OrderItem item in items) {
      count = count + item.quantity;
    }
    return count;
  }

  String statusText() {
    if (status == 'onTheWay') return 'On the way';
    if (status == 'delivered') return 'Delivered';
    if (status == 'cancelled') return 'Cancelled';
    return 'In progress';
  }

  // the order is still running
  bool isActive() {
    return status == 'inProgress' || status == 'onTheWay';
  }

  // times shown in the order steps
  DateTime packedAt() {
    return createdAt.add(const Duration(minutes: 22));
  }

  DateTime arrivalAt() {
    return createdAt.add(const Duration(hours: 2));
  }
}
