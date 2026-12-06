// Fixed numbers used in many places of the app.
// The same numbers are written in firestore.rules, so change both together.
class AppConstants {
  static const int freeDeliveryThreshold = 2000; // free delivery from Rs 2000
  static const int deliveryFee = 150; // delivery fee below Rs 2000
  static const int firstOrderNumber = 10482; // number of the first order
}
