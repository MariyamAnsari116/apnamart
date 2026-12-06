import '../utils/firestore_parse.dart';

// One line in the cart: which product, which pack and how many.
// Name, picture and price are NOT saved here; they are taken from the
// product, so the cart always shows the newest price.
// Saved in Firestore inside carts/{userId} -> items list.
class CartItem {
  String productId;
  String packLabel;
  int quantity;

  CartItem({required this.productId, required this.packLabel, required this.quantity});

  factory CartItem.fromMap(Map<String, dynamic> data) {
    return CartItem(
      productId: FsParse.toStr(data['productId']),
      packLabel: FsParse.toStr(data['packLabel']),
      quantity: FsParse.toInt(data['quantity'], 1),
    );
  }

  Map<String, dynamic> toMap() {
    return {'productId': productId, 'packLabel': packLabel, 'quantity': quantity};
  }
}
