import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/address.dart';
import '../models/cart_item.dart';
import '../models/coupon.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user_model.dart';
import '../utils/app_constants.dart';
import 'firestore_paths.dart';

// Orders: read the user's orders and place a new order.
class OrderService {
  FirebaseFirestore db = FirebaseFirestore.instance;

  // live list of this user's orders, newest first
  Stream<List<AppOrder>> watchOrders(String userId) {
    return db.collection(FirestorePaths.orders).where('userId', isEqualTo: userId).snapshots().map((snapshot) {
      List<AppOrder> orders = [];
      for (var doc in snapshot.docs) {
        orders.add(AppOrder.fromFirestore(doc.id, doc.data()));
      }
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    });
  }

  // PLACE ORDER
  // Everything happens inside ONE transaction. A transaction means:
  // all steps happen together, or (if anything is wrong) nothing happens.
  //   1. READ   the order counter, every product and the coupon
  //   2. CHECK  products, packs, stock and coupon, and calculate the
  //             prices again from Firestore (not from the phone)
  //   3. WRITE  the order, lower the stock, +1 the counter,
  //             save the coupon use and empty the cart
  // Returns the id of the new order, or throws an Exception with a message.
  Future<String> placeOrder({
    required UserModel user,
    required List<CartItem> cartItems,
    required Address address,
    required String? couponCode,
    required String deliverySlot,
  }) async {
    if (cartItems.isEmpty) {
      throw Exception('Your cart is empty.');
    }

    DocumentReference<Map<String, dynamic>> counterRef =
        db.collection(FirestorePaths.counters).doc(FirestorePaths.orders);
    DocumentReference<Map<String, dynamic>> cartRef = db.collection(FirestorePaths.carts).doc(user.id);
    DocumentReference<Map<String, dynamic>> orderRef = db.collection(FirestorePaths.orders).doc(); // new id
    DocumentReference<Map<String, dynamic>>? usageRef;
    if (couponCode != null) {
      usageRef = db
          .collection(FirestorePaths.users)
          .doc(user.id)
          .collection(FirestorePaths.couponUsage)
          .doc(couponCode);
    }

    // The transaction gives back a Map: {'orderId': ...} or {'error': ...}
    Map<String, String> result;
    try {
      result = await db.runTransaction<Map<String, String>>((transaction) async {
        // ---------- 1. READ (all reads must come before the writes) ----------
        DocumentSnapshot<Map<String, dynamic>> counterDoc = await transaction.get(counterRef);

        Map<String, Product> products = {};
        for (CartItem item in cartItems) {
          if (products.containsKey(item.productId)) {
            continue; // already read
          }
          DocumentSnapshot<Map<String, dynamic>> productDoc =
              await transaction.get(db.collection(FirestorePaths.products).doc(item.productId));
          if (!productDoc.exists || productDoc.data()!['isActive'] != true) {
            return {'error': 'An item in your cart is no longer available. Please remove it and try again.'};
          }
          products[item.productId] = Product.fromFirestore(productDoc.id, productDoc.data()!);
        }

        Coupon? coupon;
        bool couponUsed = false;
        if (couponCode != null) {
          DocumentSnapshot<Map<String, dynamic>> couponDoc =
              await transaction.get(db.collection(FirestorePaths.coupons).doc(couponCode));
          DocumentSnapshot<Map<String, dynamic>> usageDoc = await transaction.get(usageRef!);
          if (!couponDoc.exists) {
            return {'error': 'This coupon code is not valid. Please remove it and try again.'};
          }
          coupon = Coupon.fromFirestore(couponDoc.id, couponDoc.data()!);
          couponUsed = usageDoc.exists;
        }

        // ---------- 2. CHECK and CALCULATE ----------
        int subtotal = 0;
        int itemCount = 0;
        List<Map<String, dynamic>> orderItems = [];
        Map<String, int> stockNeeded = {}; // productId -> how many

        for (CartItem item in cartItems) {
          Product product = products[item.productId]!;
          PackSize? pack = product.packByLabel(item.packLabel);
          if (pack == null) {
            return {'error': 'The ${item.packLabel} pack of ${product.name} is no longer available.'};
          }

          int unitPrice = product.priceFor(pack); // price from Firestore
          subtotal = subtotal + unitPrice * item.quantity;
          itemCount = itemCount + item.quantity;
          stockNeeded[product.id] = (stockNeeded[product.id] ?? 0) + item.quantity;

          orderItems.add({
            'productId': product.id,
            'name': product.name,
            'packLabel': pack.label,
            'quantity': item.quantity,
            'unitPrice': unitPrice,
            'lineTotal': unitPrice * item.quantity,
            'image': product.image,
            'tint': product.tintText,
          });
        }

        // enough stock?
        for (String productId in stockNeeded.keys) {
          Product product = products[productId]!;
          int needed = stockNeeded[productId]!;
          if (product.stock < needed) {
            if (product.stock <= 0) {
              return {'error': '${product.name} is out of stock. Please remove it from your cart.'};
            }
            return {'error': 'Only ${product.stock} of ${product.name} left. Please reduce the quantity.'};
          }
        }

        // coupon ok?
        if (coupon != null) {
          String? problem = coupon.check(subtotal, couponUsed);
          if (problem != null) {
            return {'error': 'Coupon ${coupon.code}: $problem'};
          }
        }

        // delivery fee, discount and total
        bool freeDelivery = subtotal >= AppConstants.freeDeliveryThreshold;
        int discount = 0;
        if (coupon != null) {
          discount = coupon.discountFor(subtotal);
          if (coupon.type == 'freeDelivery') {
            freeDelivery = true;
          }
        }
        int deliveryFee = freeDelivery ? 0 : AppConstants.deliveryFee;
        int total = subtotal - discount + deliveryFee;

        // next order number: 10482, 10483, 10484 ...
        int orderNumber = AppConstants.firstOrderNumber;
        if (counterDoc.exists) {
          orderNumber = (counterDoc.data()!['value'] as num).toInt() + 1;
        }

        // ---------- 3. WRITE ----------
        transaction.set(orderRef, {
          'userId': user.id,
          'number': orderNumber.toString(),
          'status': 'inProgress',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'items': orderItems,
          'itemCount': itemCount,
          'subtotal': subtotal,
          'discount': discount,
          'deliveryFee': deliveryFee,
          'total': total,
          'couponCode': coupon == null ? null : coupon.code,
          'paymentMethod': 'Cash on Delivery',
          'deliverySlot': deliverySlot,
          'customer': {'name': user.name, 'email': user.email, 'phone': user.phone},
          'deliveryAddress': {
            'id': address.id,
            'label': address.label,
            'text': address.shortText(),
            'street': address.street,
            'area': address.area,
            'city': address.city,
            'province': address.province,
            'postalCode': address.postalCode,
            'phone': address.phone,
            'note': address.note,
          },
        });

        // lower the stock of each product
        for (String productId in stockNeeded.keys) {
          transaction.update(db.collection(FirestorePaths.products).doc(productId), {
            'stock': products[productId]!.stock - stockNeeded[productId]!,
          });
        }

        // save the new order number
        if (counterDoc.exists) {
          transaction.update(counterRef, {'value': orderNumber});
        } else {
          transaction.set(counterRef, {'value': orderNumber});
        }

        // remember that this user used a one-time coupon
        if (coupon != null && coupon.oneTimePerUser) {
          transaction.set(usageRef!, {
            'orderId': orderRef.id,
            'usedAt': FieldValue.serverTimestamp(),
          });
        }

        // empty the cart
        transaction.set(cartRef, {
          'userId': user.id,
          'items': [],
          'couponCode': null,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        return {'orderId': orderRef.id};
      });
    } on FirebaseException catch (e) {
      // problem with Firebase itself
      if (e.code == 'permission-denied') {
        throw Exception('Your order could not be checked. Please make sure the Firestore rules are deployed.');
      }
      if (e.code == 'unavailable') {
        throw Exception('No internet connection. Please check your connection and try again.');
      }
      throw Exception('We could not place your order. Please try again.');
    }

    if (result['error'] != null) {
      throw Exception(result['error']);
    }
    return result['orderId']!;
  }
}
