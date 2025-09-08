import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  FlutterSecureStorage storage = const FlutterSecureStorage();
  bool isLoggedIn = false;

  storeItem({String? key, String? value}) async {
    try {
      // ✅ Add timeout to prevent hanging on slow storage
      await storage
          .write(key: key!, value: value)
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint("❌ Storage write error for key '$key': $e");
      // Don't throw - let the app continue
    }
  }

  Future<dynamic> readItem({String? key}) async {
    try {
      // ✅ Add timeout to prevent hanging on slow storage
      final value =
          await storage.read(key: key!).timeout(const Duration(seconds: 5));
      return value;
    } catch (e) {
      debugPrint("❌ Storage read error for key '$key': $e");
      return null;
    }
  }

  deleteItem({String? key}) async {
    try {
      // ✅ Add timeout to prevent hanging on slow storage
      await storage.delete(key: key!).timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint("❌ Storage delete error for key '$key': $e");
      // Don't throw - let the app continue
    }
  }

  deleteAllItems() async {
    try {
      // ✅ Add timeout to prevent hanging on slow storage
      await storage.deleteAll().timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint("❌ Storage delete all error: $e");
      // Don't throw - let the app continue
    }
  }

  Future<void> saveThemeMode(String mode) async {
    try {
      // ✅ Add timeout to prevent hanging on slow storage
      await storage
          .write(key: "theme_mode", value: mode)
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint("❌ Storage save theme mode error: $e");
      // Don't throw - let the app continue
    }
  }

  Future<String?> getThemeMode() async {
    try {
      // ✅ Add timeout to prevent hanging on slow storage
      return await storage
          .read(key: "theme_mode")
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint("❌ Storage get theme mode error: $e");
      return null;
    }
  }

  Future<void> setBool(String key, bool value) async {
    try {
      // ✅ Add timeout to prevent hanging on slow storage
      await storage
          .write(key: key, value: value.toString())
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint("❌ Storage set bool error for key '$key': $e");
      // Don't throw - let the app continue
    }
  }

  Future<bool?> getBool(String key) async {
    try {
      // ✅ Add timeout to prevent hanging on slow storage
      final value =
          await storage.read(key: key).timeout(const Duration(seconds: 5));
      if (value == null) return null;
      return value.toLowerCase() == 'true';
    } catch (e) {
      debugPrint("❌ Storage get bool error for key '$key': $e");
      return null;
    }
  }

}
