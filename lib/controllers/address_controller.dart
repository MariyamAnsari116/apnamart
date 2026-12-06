import 'dart:async';
import 'package:flutter/material.dart';
import '../models/address.dart';
import '../services/address_service.dart';

// Holds the saved addresses of the logged in user (live from Firestore).
class AddressController extends ChangeNotifier {
  AddressService service = AddressService();

  String? userId;
  List<Address> addresses = [];
  StreamSubscription? listener;

  // called by SessionBinder after login (userId) or logout (null)
  void attachUser(String? newUserId) {
    listener?.cancel();
    userId = newUserId;
    addresses = [];
    notifyListeners();
    if (newUserId == null) return;

    listener = service.watchAddresses(newUserId).listen((data) {
      addresses = data;
      notifyListeners();
    }, onError: (error) {});
  }

  // the default address (first in the list), or null
  Address? get defaultAddress {
    if (addresses.isEmpty) return null;
    return addresses[0];
  }

  Address? byId(String id) {
    for (Address address in addresses) {
      if (address.id == id) return address;
    }
    return null;
  }

  // add a new address (empty id) or update an old one
  Future<void> save(Address address) async {
    if (userId == null) return;
    if (address.id.isEmpty) {
      address.id = service.newId(userId!);
    }
    if (addresses.isEmpty) {
      address.isDefault = true; // the first address is always default
    }
    await service.saveAddress(userId!, address, addresses);
  }

  Future<void> delete(Address address) async {
    if (userId == null) return;
    // if we delete the default address, the next one becomes default
    Address? newDefault;
    if (address.isDefault) {
      for (Address other in addresses) {
        if (other.id != address.id) {
          newDefault = other;
          break;
        }
      }
    }
    await service.deleteAddress(userId!, address, newDefault);
  }
}
