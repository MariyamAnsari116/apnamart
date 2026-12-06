import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/coupon.dart';
import '../models/hero_banner.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../utils/firestore_parse.dart';
import 'firestore_paths.dart';

// Shop data from Firestore: products, categories, banners and coupons.
// The "watch" functions return a Stream = live data. When the shop owner
// changes something in the Firebase console, the app updates by itself.
class CatalogService {
  FirebaseFirestore db = FirebaseFirestore.instance;

  // active documents of a collection, sorted by their "sortOrder" number
  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> watchActive(String collection) {
    return db.collection(collection).where('isActive', isEqualTo: true).snapshots().map((snapshot) {
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs = List.from(snapshot.docs);
      docs.sort((a, b) {
        int first = FsParse.toInt(a.data()['sortOrder'], 9999);
        int second = FsParse.toInt(b.data()['sortOrder'], 9999);
        return first.compareTo(second);
      });
      return docs;
    });
  }

  Stream<List<Product>> watchProducts() {
    return watchActive(FirestorePaths.products).map((docs) {
      List<Product> products = [];
      for (var doc in docs) {
        products.add(Product.fromFirestore(doc.id, doc.data()));
      }
      return products;
    });
  }

  Stream<List<ProductCategory>> watchCategories() {
    return watchActive(FirestorePaths.categories).map((docs) {
      List<ProductCategory> categories = [];
      for (var doc in docs) {
        categories.add(ProductCategory.fromFirestore(doc.id, doc.data()));
      }
      return categories;
    });
  }

  Stream<List<HeroBanner>> watchBanners() {
    return watchActive(FirestorePaths.banners).map((docs) {
      List<HeroBanner> banners = [];
      for (var doc in docs) {
        banners.add(HeroBanner.fromFirestore(doc.id, doc.data()));
      }
      return banners;
    });
  }

  Stream<List<Coupon>> watchCoupons() {
    return watchActive(FirestorePaths.coupons).map((docs) {
      List<Coupon> coupons = [];
      for (var doc in docs) {
        coupons.add(Coupon.fromFirestore(doc.id, doc.data()));
      }
      return coupons;
    });
  }

  // read one coupon by its code. null = wrong code
  Future<Coupon?> fetchCoupon(String code) async {
    code = code.trim().toUpperCase();
    if (code.isEmpty || code.contains('/')) {
      return null;
    }
    DocumentSnapshot<Map<String, dynamic>> doc = await db.collection(FirestorePaths.coupons).doc(code).get();
    if (!doc.exists) {
      return null;
    }
    return Coupon.fromFirestore(doc.id, doc.data()!);
  }

  // did this user already use this one-time coupon?
  Future<bool> hasUsedCoupon(String userId, String code) async {
    DocumentSnapshot<Map<String, dynamic>> doc = await db
        .collection(FirestorePaths.users)
        .doc(userId)
        .collection(FirestorePaths.couponUsage)
        .doc(code)
        .get();
    return doc.exists;
  }
}
