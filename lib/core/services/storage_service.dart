import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static late SharedPreferences _prefs;
  static final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  // Secure Storage (for tokens, passwords)
  static Future<void> setSecure(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }
  
  static Future<String?> getSecure(String key) async {
    return await _secureStorage.read(key: key);
  }
  
  static Future<void> deleteSecure(String key) async {
    await _secureStorage.delete(key: key);
  }
  
  // Shared Preferences (for non-sensitive data)
  static Future<void> set(String key, dynamic value) async {
    if (value is String) {
      await _prefs.setString(key, value);
    } else if (value is int) {
      await _prefs.setInt(key, value);
    } else if (value is bool) {
      await _prefs.setBool(key, value);
    } else if (value is double) {
      await _prefs.setDouble(key, value);
    } else if (value is List<String>) {
      await _prefs.setStringList(key, value);
    }
  }
  
  static dynamic get(String key) {
    return _prefs.get(key);
  }
  
  static String? getString(String key) {
    return _prefs.getString(key);
  }
  
  static int? getInt(String key) {
    return _prefs.getInt(key);
  }
  
  static bool? getBool(String key) {
    return _prefs.getBool(key);
  }
  
  static Future<void> remove(String key) async {
    await _prefs.remove(key);
  }
  
  static Future<void> clear() async {
    await _prefs.clear();
    await _secureStorage.deleteAll();
  }
}