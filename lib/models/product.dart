import 'package:flutter/material.dart';
import '../utils/firestore_parse.dart';

// One pack size of a product. Example: "500 g" costs half (multiplier 0.5)
class PackSize {
  String label;
  double multiplier;

  PackSize({required this.label, required this.multiplier});
}

// One product. Comes from the "products" collection in Firestore.
class Product {
  String id;
  String name;
  String unit;
  String categoryId;
  String subCategory;
  int price;
  int oldPrice; // 0 = no old price
  String badge;
  double rating;
  int reviews;
  String image;
  Color tint;
  String tintText; // the same color as text, example "#FCE3DC"
  String description;
  int stock;
  bool isDealOfTheDay;
  List<PackSize> packs;
  Map<String, dynamic> nutrition;

  Product({
    required this.id,
    required this.name,
    required this.unit,
    required this.categoryId,
    required this.subCategory,
    required this.price,
    required this.oldPrice,
    required this.badge,
    required this.rating,
    required this.reviews,
    required this.image,
    required this.tint,
    required this.tintText,
    required this.description,
    required this.stock,
    required this.isDealOfTheDay,
    required this.packs,
    required this.nutrition,
  });

  // Make a Product from a Firestore document
  factory Product.fromFirestore(String id, Map<String, dynamic> data) {
    // read the list of packs
    List<PackSize> packList = [];
    if (data['packs'] is List) {
      for (var pack in data['packs']) {
        packList.add(PackSize(
          label: FsParse.toStr(pack['label']),
          multiplier: FsParse.toDouble(pack['multiplier'], 1),
        ));
      }
    }
    // no packs -> one pack from the unit
    if (packList.isEmpty) {
      packList.add(PackSize(label: FsParse.toStr(data['unit'], '1 piece'), multiplier: 1));
    }

    // nutrition table (a default one if missing)
    Map<String, dynamic> nutritionMap = {
      'Energy': '18 kcal',
      'Carbohydrates': '3.9 g',
      'Protein': '0.9 g',
      'Fat': '0.2 g',
      'Fibre': '1.2 g',
    };
    if (data['nutrition'] is Map) {
      nutritionMap = Map<String, dynamic>.from(data['nutrition']);
    }

    return Product(
      id: id,
      name: FsParse.toStr(data['name']),
      unit: FsParse.toStr(data['unit']),
      categoryId: FsParse.toStr(data['categoryId']),
      subCategory: FsParse.toStr(data['subCategory']),
      price: FsParse.toInt(data['price']),
      oldPrice: FsParse.toInt(data['oldPrice']),
      badge: FsParse.toStr(data['badge']),
      rating: FsParse.toDouble(data['rating']),
      reviews: FsParse.toInt(data['reviews']),
      image: FsParse.toStr(data['image']),
      tint: FsParse.toColor(data['tint']),
      tintText: FsParse.toStr(data['tint']),
      description: FsParse.toStr(data['description']),
      stock: FsParse.toInt(data['stock']),
      isDealOfTheDay: FsParse.toBool(data['isDealOfTheDay']),
      packs: packList,
      nutrition: nutritionMap,
    );
  }

  bool inStock() {
    return stock > 0;
  }

  // price of one pack. Example: price 180, pack 0.5 -> 90
  int priceFor(PackSize pack) {
    return (price * pack.multiplier).round();
  }

  // Example: old price 220, price 180 -> 18 (%)
  int discountPercent() {
    if (oldPrice <= price) {
      return 0;
    }
    return ((oldPrice - price) * 100 / oldPrice).round();
  }

  // the normal pack (multiplier 1), else the first pack
  PackSize defaultPack() {
    for (PackSize pack in packs) {
      if (pack.multiplier == 1) {
        return pack;
      }
    }
    return packs[0];
  }

  // find a pack by its label. Returns null if it is not there.
  PackSize? packByLabel(String label) {
    for (PackSize pack in packs) {
      if (pack.label == label) {
        return pack;
      }
    }
    return null;
  }
}
