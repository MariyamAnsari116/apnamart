import '../utils/firestore_parse.dart';

// The logged in user. Saved in Firestore at users/{userId}.
class UserModel {
  String id;
  String name;
  String email;
  String phone; // without +92, example "3001234567"

  UserModel({required this.id, required this.name, required this.email, required this.phone});

  factory UserModel.fromFirestore(String id, Map<String, dynamic> data) {
    return UserModel(
      id: id,
      name: FsParse.toStr(data['name']),
      email: FsParse.toStr(data['email']),
      phone: FsParse.toStr(data['phone']),
    );
  }

  // Example: "Ayesha Khan" -> "Ayesha"
  String firstName() {
    if (name.trim().isEmpty) return 'there';
    return name.trim().split(' ')[0];
  }

  // Example: "+92 300 1234567"
  String displayPhone() {
    if (phone.length != 10) return phone;
    return '+92 ${phone.substring(0, 3)} ${phone.substring(3)}';
  }
}
