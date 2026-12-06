import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/local_storage_service.dart';

// Search products by name, and remember the last 6 searches on the phone.
class ProductSearchController extends ChangeNotifier {
  LocalStorage storage = LocalStorage();
  List<String> recentSearches = [];

  ProductSearchController() {
    loadRecent();
  }

  Future<void> loadRecent() async {
    recentSearches = await storage.loadRecentSearches();
    notifyListeners();
  }

  void addRecent(String text) {
    text = text.trim();
    if (text.isEmpty) return;
    recentSearches.remove(text);
    recentSearches.insert(0, text);
    if (recentSearches.length > 6) {
      recentSearches = recentSearches.sublist(0, 6);
    }
    notifyListeners();
    storage.saveRecentSearches(recentSearches);
  }

  void clearRecent() {
    recentSearches = [];
    notifyListeners();
    storage.saveRecentSearches(recentSearches);
  }

  // products whose name, sub category or category has the text
  List<Product> search(String query, List<Product> products) {
    query = query.trim().toLowerCase();
    List<Product> results = [];
    if (query.isEmpty) return results;
    for (Product product in products) {
      if (product.name.toLowerCase().contains(query) ||
          product.subCategory.toLowerCase().contains(query) ||
          product.categoryId.toLowerCase().contains(query)) {
        results.add(product);
      }
    }
    return results;
  }
}
