// Small tests for our helper code. They do not need Firebase.
// Run them with:  flutter test

import 'package:apna_mart/models/coupon.dart';
import 'package:apna_mart/models/product.dart';
import 'package:apna_mart/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('money text', () {
    expect(Formatters.money(1160), 'Rs. 1,160');
    expect(Formatters.money(90), 'Rs. 90');
  });

  test('product from Firestore data', () {
    Product product = Product.fromFirestore('p1', {
      'name': 'Fresh Tomatoes',
      'unit': '1 kg',
      'price': 180,
      'oldPrice': 220,
      'stock': 5,
    });
    expect(product.name, 'Fresh Tomatoes');
    expect(product.inStock(), true);
    expect(product.discountPercent(), 18);
  });

  test('flat coupon', () {
    Coupon coupon = Coupon.fromFirestore('save100', {
      'type': 'flat',
      'value': 100,
      'minSubtotal': 500,
      'isActive': true,
    });
    expect(coupon.code, 'SAVE100');
    expect(coupon.discountFor(1000), 100);
    expect(coupon.check(300, false) != null, true); // cart too small
    expect(coupon.check(800, false), null); // OK
  });
}
