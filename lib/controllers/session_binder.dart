import 'auth_controller.dart';
import 'address_controller.dart';
import 'cart_controller.dart';
import 'order_controller.dart';

// When a user logs in, this class tells the Cart, Address and Order
// controllers to load THAT user's data. When the user logs out,
// it tells them to clear the data.
class SessionBinder {
  AuthController auth;
  CartController cart;
  AddressController addresses;
  OrderController orders;
  String? lastUserId;

  SessionBinder(this.auth, this.cart, this.addresses, this.orders) {
    auth.addListener(update); // run update() every time AuthController changes
    update();
  }

  void update() {
    String? userId = auth.user?.id;
    if (userId == lastUserId) {
      return; // same user, nothing to do
    }
    lastUserId = userId;
    cart.attachUser(userId);
    addresses.attachUser(userId);
    orders.attachUser(userId);
  }
}
