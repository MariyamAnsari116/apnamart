import 'package:flutter/material.dart';

// Remembers which bottom tab is open: 0 Home, 1 Categories, 2 Cart, 3 Orders, 4 Profile
class NavController extends ChangeNotifier {
  int currentIndex = 0;

  void setIndex(int index) {
    currentIndex = index;
    notifyListeners(); // tell the screens to build again
  }
}
