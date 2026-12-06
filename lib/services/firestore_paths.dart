// Names of all Firestore collections, written in one place.
//
//   users/{userId}                     name, email, phone
//   users/{userId}/addresses/{id}      saved addresses
//   users/{userId}/couponUsage/{code}  one-time coupons this user used
//   carts/{userId}                     items in the cart + applied coupon
//   orders/{orderId}                   all orders (each has a userId)
//   products, categories, banners, coupons   shop data
//   counters/orders                    last order number
class FirestorePaths {
  static const String users = 'users';
  static const String addresses = 'addresses';
  static const String couponUsage = 'couponUsage';
  static const String carts = 'carts';
  static const String orders = 'orders';
  static const String products = 'products';
  static const String categories = 'categories';
  static const String banners = 'banners';
  static const String coupons = 'coupons';
  static const String counters = 'counters';
}
