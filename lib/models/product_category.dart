import 'package:flutter/material.dart';
import '../utils/firestore_parse.dart';

// One category. Comes from the "categories" collection in Firestore.
class ProductCategory {
  String id;
  String name;
  String image;
  Color tint;
  List<String> subCategories;
  int itemCount; // counted from the products by CatalogController

  ProductCategory({
    required this.id,
    required this.name,
    required this.image,
    required this.tint,
    required this.subCategories,
    this.itemCount = 0,
  });

  factory ProductCategory.fromFirestore(String id, Map<String, dynamic> data) {
    return ProductCategory(
      id: id,
      name: FsParse.toStr(data['name']),
      image: FsParse.toStr(data['image']),
      tint: FsParse.toColor(data['tint']),
      subCategories: FsParse.toStringList(data['subCategories']),
    );
  }
}
