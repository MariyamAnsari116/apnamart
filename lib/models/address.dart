import '../utils/firestore_parse.dart';

// One saved address. Saved at users/{userId}/addresses/{addressId}
class Address {
  String id;
  String label; // Home, Office or Other
  String street;
  String area;
  String city;
  String province;
  String postalCode;
  String note;
  String phone;
  bool isDefault;

  Address({
    required this.id,
    required this.label,
    required this.street,
    required this.area,
    required this.city,
    this.province = 'Punjab',
    this.postalCode = '',
    this.note = '',
    this.phone = '',
    this.isDefault = false,
  });

  factory Address.fromFirestore(String id, Map<String, dynamic> data) {
    return Address(
      id: id,
      label: FsParse.toStr(data['label'], 'Home'),
      street: FsParse.toStr(data['street']),
      area: FsParse.toStr(data['area']),
      city: FsParse.toStr(data['city']),
      province: FsParse.toStr(data['province'], 'Punjab'),
      postalCode: FsParse.toStr(data['postalCode']),
      note: FsParse.toStr(data['note']),
      phone: FsParse.toStr(data['phone']),
      isDefault: FsParse.toBool(data['isDefault']),
    );
  }

  // Change the address into a Map to save in Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'label': label,
      'street': street,
      'area': area,
      'city': city,
      'province': province,
      'postalCode': postalCode,
      'note': note,
      'phone': phone,
      'isDefault': isDefault,
    };
  }

  // "House 24, Street 7, Gulberg III"
  String line1() {
    return '$street, $area';
  }

  // "Lahore, Punjab"
  String line2() {
    return '$city, $province';
  }

  // "House 24, Street 7, Gulberg III, Lahore"
  String shortText() {
    return '$street, $area, $city';
  }
}
