import 'package:firebase_auth/firebase_auth.dart';

// Firebase Authentication: login, register, password reset, email change, logout.
// If something goes wrong, Firebase throws a FirebaseAuthException.
// The AuthController catches it and uses getErrorMessage() to show a simple message.
class AuthService {
  FirebaseAuth auth = FirebaseAuth.instance;

  // the logged in Firebase user (null if nobody is logged in)
  User? get currentUser => auth.currentUser;

  Future<User> login(String email, String password) async {
    UserCredential result = await auth.signInWithEmailAndPassword(email: email, password: password);
    return result.user!;
  }

  Future<User> register(String name, String email, String password) async {
    UserCredential result = await auth.createUserWithEmailAndPassword(email: email, password: password);
    await result.user!.updateDisplayName(name);
    return result.user!;
  }

  // Firebase sends an email with a link to set a new password
  Future<void> sendResetEmail(String email) async {
    await auth.sendPasswordResetEmail(email: email);
  }

  // Firebase sends a link to the new email. The login email changes
  // only after the user opens that link.
  Future<void> changeEmail(String newEmail) async {
    await auth.currentUser!.verifyBeforeUpdateEmail(newEmail);
  }

  Future<void> logout() async {
    await auth.signOut();
  }

  // Firebase error code -> simple message
  String getErrorMessage(String code) {
    if (code == 'invalid-credential' || code == 'wrong-password' || code == 'user-not-found') {
      return 'Email or password is incorrect. Please try again.';
    } else if (code == 'invalid-email') {
      return 'Enter a valid email address';
    } else if (code == 'email-already-in-use') {
      return 'An account with this email already exists.';
    } else if (code == 'weak-password') {
      return 'Please choose a stronger password.';
    } else if (code == 'user-disabled') {
      return 'This account has been disabled.';
    } else if (code == 'requires-recent-login') {
      return 'For your security, please log out and log in again, then try again.';
    } else if (code == 'network-request-failed') {
      return 'No internet connection. Please try again.';
    } else if (code == 'too-many-requests') {
      return 'Too many attempts. Please wait and try again.';
    } else {
      return 'Something went wrong. Please try again.';
    }
  }
}
