import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import 'firestore_paths.dart';

// Reads and writes the user's document: users/{userId}
class ProfileService {
  FirebaseFirestore db = FirebaseFirestore.instance;

  // make the user's document (after register)
  Future<UserModel> createProfile(String userId, String name, String email, String phone) async {
    await db.collection(FirestorePaths.users).doc(userId).set({
      'uid': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return UserModel(id: userId, name: name, email: email, phone: phone);
  }

  // read the user's document after login.
  // If it is missing (account made in the Firebase console), make it.
  Future<UserModel> getProfile(User user) async {
    DocumentSnapshot<Map<String, dynamic>> doc = await db.collection(FirestorePaths.users).doc(user.uid).get();

    if (!doc.exists) {
      String email = user.email ?? '';
      String name = user.displayName ?? email.split('@')[0];
      return createProfile(user.uid, name, email, '');
    }

    UserModel profile = UserModel.fromFirestore(user.uid, doc.data()!);

    // the user changed the email (with the link) -> save the new email
    if (user.email != null && user.email != profile.email) {
      try {
        await doc.reference.update({'email': user.email, 'updatedAt': FieldValue.serverTimestamp()});
        profile.email = user.email!;
      } catch (e) {
        // not important, we try again at the next login
      }
    }
    return profile;
  }

  Future<void> updateProfile(String userId, String name, String phone) async {
    await db.collection(FirestorePaths.users).doc(userId).update({
      'name': name,
      'phone': phone,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
