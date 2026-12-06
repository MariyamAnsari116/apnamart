import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import 'firestore_paths.dart';

// The cart as it is saved in Firestore: items + applied coupon code
class StoredCart {
  List<CartItem> items;
  String? couponCode;

  StoredCart(this.items, this.couponCode);
}

// Reads and saves the cart document: carts/{userId}
class CartService {
  FirebaseFirestore db = FirebaseFirestore.instance;

  Future<StoredCart> loadCart(String userId) async {
    DocumentSnapshot<Map<String, dynamic>> doc = await db.collection(FirestorePaths.carts).doc(userId).get();
    if (!doc.exists) {
      return StoredCart([], null); // empty cart
    }

    List<CartItem> items = [];
    var savedItems = doc.data()!['items'];
    if (savedItems is List) {
      for (var item in savedItems) {
        items.add(CartItem.fromMap(Map<String, dynamic>.from(item)));
      }
    }

    String? code = doc.data()!['couponCode'];
    return StoredCart(items, code);
  }

  Future<void> saveCart(String userId, List<CartItem> items, String? couponCode) async {
    List<Map<String, dynamic>> itemMaps = [];
    for (CartItem item in items) {
      itemMaps.add(item.toMap());
    }
    await db.collection(FirestorePaths.carts).doc(userId).set({
      'userId': userId,
      'items': itemMaps,
      'couponCode': couponCode,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
