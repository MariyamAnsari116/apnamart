import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/address.dart';
import 'firestore_paths.dart';

// Saved addresses: users/{userId}/addresses
class AddressService {
  FirebaseFirestore db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> addressesOf(String userId) {
    return db.collection(FirestorePaths.users).doc(userId).collection(FirestorePaths.addresses);
  }

  // live list of addresses, the default address first
  Stream<List<Address>> watchAddresses(String userId) {
    return addressesOf(userId).snapshots().map((snapshot) {
      List<Address> list = [];
      for (var doc in snapshot.docs) {
        list.add(Address.fromFirestore(doc.id, doc.data()));
      }
      list.sort((a, b) {
        if (a.isDefault == b.isDefault) return a.label.compareTo(b.label);
        return a.isDefault ? -1 : 1;
      });
      return list;
    });
  }

  // a new empty id for a new address
  String newId(String userId) {
    return addressesOf(userId).doc().id;
  }

  // save (add or update) an address.
  // Only one address can be default, so the others are set to false.
  Future<void> saveAddress(String userId, Address address, List<Address> others) async {
    Map<String, dynamic> data = address.toFirestore();
    data['updatedAt'] = FieldValue.serverTimestamp();
    await addressesOf(userId).doc(address.id).set(data);

    if (address.isDefault) {
      for (Address other in others) {
        if (other.id != address.id && other.isDefault) {
          await addressesOf(userId).doc(other.id).update({'isDefault': false});
        }
      }
    }
  }

  // delete an address. If it was the default, another one becomes default.
  Future<void> deleteAddress(String userId, Address address, Address? newDefault) async {
    await addressesOf(userId).doc(address.id).delete();
    if (newDefault != null) {
      await addressesOf(userId).doc(newDefault.id).update({'isDefault': true});
    }
  }
}
