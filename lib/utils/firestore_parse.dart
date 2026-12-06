import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'app_colors.dart';

// Data typed by hand in the Firebase console can be wrong
// (for example "12" as text instead of the number 12, or a missing field).
// These small functions read a value safely and give a default if it is wrong.
class FsParse {
  static int toInt(dynamic value, [int defaultValue = 0]) {
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  static double toDouble(dynamic value, [double defaultValue = 0]) {
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  static String toStr(dynamic value, [String defaultValue = '']) {
    if (value == null) return defaultValue;
    return value.toString();
  }

  static bool toBool(dynamic value, [bool defaultValue = false]) {
    if (value is bool) return value;
    return defaultValue;
  }

  // Firestore Timestamp -> DateTime (null if missing)
  static DateTime? toDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    return null;
  }

  // "#FCE3DC" -> Color
  static Color toColor(dynamic value) {
    String hex = toStr(value).replaceAll('#', '');
    if (hex.length != 6) return AppColors.tileLeaf;
    int? number = int.tryParse('FF$hex', radix: 16);
    if (number == null) return AppColors.tileLeaf;
    return Color(number);
  }

  // list of texts. Example: ["Tomatoes", "Onions"]
  static List<String> toStringList(dynamic value) {
    List<String> list = [];
    if (value is List) {
      for (var item in value) {
        list.add(item.toString());
      }
    }
    return list;
  }
}
