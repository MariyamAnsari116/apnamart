import 'package:shared_preferences/shared_preferences.dart';

// Saves small things on the phone (not in Firebase).
// Only the recent searches are saved here.
class LocalStorage {
  Future<List<String>> loadRecentSearches() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('recent_searches') ?? [];
  }

  Future<void> saveRecentSearches(List<String> searches) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('recent_searches', searches);
  }

  // The first version of the app saved users, cart and orders on the phone.
  // Now they are in Firebase, so we delete the old data once.
  Future<void> clearLegacyData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> oldKeys = ['accounts', 'session_user', 'cart', 'cart_coupon', 'addresses', 'orders'];
    for (String key in oldKeys) {
      await prefs.remove(key);
    }
  }
}
