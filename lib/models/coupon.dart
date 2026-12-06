import '../utils/firestore_parse.dart';

// One coupon. Comes from the "coupons" collection (document id = code).
// type is "flat" (money off) or "freeDelivery"
class Coupon {
  String code;
  String title;
  String description;
  String badgeTop;
  String badgeBottom;
  String type;
  int value;
  int minSubtotal;
  bool isActive;
  bool oneTimePerUser; // true = each user can use it only once
  DateTime? expiresAt;

  Coupon({
    required this.code,
    required this.title,
    required this.description,
    required this.badgeTop,
    required this.badgeBottom,
    required this.type,
    required this.value,
    required this.minSubtotal,
    required this.isActive,
    required this.oneTimePerUser,
    this.expiresAt,
  });

  factory Coupon.fromFirestore(String id, Map<String, dynamic> data) {
    return Coupon(
      code: id.toUpperCase(),
      title: FsParse.toStr(data['title']),
      description: FsParse.toStr(data['description']),
      badgeTop: FsParse.toStr(data['badgeTop']),
      badgeBottom: FsParse.toStr(data['badgeBottom']),
      type: FsParse.toStr(data['type'], 'flat'),
      value: FsParse.toInt(data['value']),
      minSubtotal: FsParse.toInt(data['minSubtotal']),
      isActive: FsParse.toBool(data['isActive']),
      oneTimePerUser: FsParse.toBool(data['oneTimePerUser']),
      expiresAt: FsParse.toDate(data['expiresAt']),
    );
  }

  bool isExpired() {
    return expiresAt != null && expiresAt!.isBefore(DateTime.now());
  }

  // money off for this subtotal (never more than the subtotal)
  int discountFor(int subtotal) {
    if (type != 'flat') {
      return 0;
    }
    if (value > subtotal) {
      return subtotal;
    }
    return value;
  }

  // Check the coupon. Returns null if OK, or a message.
  String? check(int subtotal, bool alreadyUsed) {
    if (!isActive) return 'This coupon is no longer active.';
    if (isExpired()) return 'This coupon has expired.';
    if (oneTimePerUser && alreadyUsed) return 'You have already used this coupon.';
    if (subtotal < minSubtotal) return 'Add ${minSubtotal - subtotal} more rupees to use this coupon.';
    return null;
  }
}
