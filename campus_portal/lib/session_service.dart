import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SessionService {
  static final SessionService _instance = SessionService._internal();
  factory SessionService() => _instance;
  SessionService._internal();

  static const String _userKey = 'user';
  static const String _isLoggedInKey = 'isLoggedIn';

  Future<void> saveUser(Map<String, dynamic> user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, json.encode(user));
      await prefs.setBool(_isLoggedInKey, true);
      print('✅ User saved: ${user['nim']}');
    } catch (e) {
      print('❌ Error saving user: $e');
    }
  }

  Future<Map<String, dynamic>?> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);
      if (userJson != null && userJson.isNotEmpty) {
        return json.decode(userJson);
      }
      return null;
    } catch (e) {
      print('❌ Error getting user: $e');
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
      final userJson = prefs.getString(_userKey);

      // Cek kedua kondisi
      if (!isLoggedIn || userJson == null || userJson.isEmpty) {
        return false;
      }
      return true;
    } catch (e) {
      print('❌ Error checking login: $e');
      return false;
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Clear semua data session
      await prefs.remove(_userKey);
      await prefs.remove(_isLoggedInKey);

      // Clear semua keys (optional)
      // await prefs.clear();

      print('✅ Logout successful - session cleared');

    } catch (e) {
      print('❌ Error during logout: $e');
    }
  }
}