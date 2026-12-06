import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

// Holds the logged in user, and does login / register / logout.
// Screens read it with context.watch<AuthController>() or context.read<AuthController>().
class AuthController extends ChangeNotifier {
  AuthService authService = AuthService();
  ProfileService profileService = ProfileService();

  UserModel? user; // null = nobody is logged in
  bool isLoading = false; // true while waiting for Firebase
  String? errorMessage; // red message on the screen
  String? infoMessage; // green message on the screen

  bool get isLoggedIn => user != null;

  // Called once in main.dart: Firebase remembers the last login.
  Future<void> init() async {
    User? firebaseUser = authService.currentUser;
    if (firebaseUser == null) {
      return;
    }
    try {
      user = await profileService.getProfile(firebaseUser).timeout(const Duration(seconds: 8));
    } catch (e) {
      // no internet: use what Firebase Auth already knows
      user = UserModel(
        id: firebaseUser.uid,
        name: firebaseUser.displayName ?? '',
        email: firebaseUser.email ?? '',
        phone: '',
      );
    }
    notifyListeners();
  }

  void startLoading() {
    isLoading = true;
    errorMessage = null;
    infoMessage = null;
    notifyListeners();
  }

  void stopLoading() {
    isLoading = false;
    notifyListeners();
  }

  void clearMessages() {
    errorMessage = null;
    infoMessage = null;
    notifyListeners();
  }

  // returns true when login worked
  Future<bool> login(String email, String password) async {
    if (isLoading) return false; // stop double taps
    startLoading();
    try {
      User firebaseUser = await authService.login(email.trim(), password);
      user = await profileService.getProfile(firebaseUser);
      stopLoading();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = authService.getErrorMessage(e.code);
    } catch (e) {
      // login worked but the profile could not be loaded -> log out again
      errorMessage = 'Could not load your profile. Please check your internet and try again.';
      await authService.logout();
      user = null;
    }
    stopLoading();
    return false;
  }

  Future<bool> register(String name, String email, String phone, String password) async {
    if (isLoading) return false;
    startLoading();
    try {
      User firebaseUser = await authService.register(name.trim(), email.trim(), password);
      user = await profileService.createProfile(firebaseUser.uid, name.trim(), email.trim(), phone);
      stopLoading();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = authService.getErrorMessage(e.code);
    } catch (e) {
      errorMessage = 'Your account was made, but the profile could not be saved. Please log in.';
    }
    stopLoading();
    return false;
  }

  Future<bool> sendResetLink(String email) async {
    startLoading();
    try {
      await authService.sendResetEmail(email.trim());
      infoMessage = 'Link sent. Check your inbox and spam folder.';
      stopLoading();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = authService.getErrorMessage(e.code);
    } catch (e) {
      errorMessage = 'Something went wrong. Please try again.';
    }
    stopLoading();
    return false;
  }

  // "Change password" on the profile: send the reset email to the user
  Future<bool> sendPasswordChangeLink() async {
    if (user == null) return false;
    return sendResetLink(user!.email);
  }

  // save name and phone. If the email changed, Firebase sends a link first.
  Future<bool> updateProfile(String name, String email, String phone) async {
    if (user == null) return false;
    startLoading();
    try {
      await profileService.updateProfile(user!.id, name.trim(), phone);
      user!.name = name.trim();
      user!.phone = phone;

      if (email.trim().toLowerCase() != user!.email.toLowerCase()) {
        await authService.changeEmail(email.trim());
        infoMessage = 'We sent a confirmation link to ${email.trim()}. Your email changes after you open it.';
      }
      stopLoading();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = authService.getErrorMessage(e.code);
    } catch (e) {
      errorMessage = 'Could not update your profile. Please try again.';
    }
    stopLoading();
    return false;
  }

  Future<void> logout() async {
    await authService.logout();
    user = null;
    notifyListeners();
  }
}
