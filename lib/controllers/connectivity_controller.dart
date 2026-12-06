import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

// Knows if the phone is online or offline (used on the Checkout screen).
class ConnectivityController extends ChangeNotifier {
  bool isOffline = false;

  ConnectivityController() {
    // check once now, and then every time the network changes
    Connectivity().checkConnectivity().then(update);
    Connectivity().onConnectivityChanged.listen(update);
  }

  void update(List<ConnectivityResult> results) {
    isOffline = results.contains(ConnectivityResult.none);
    notifyListeners();
  }
}
