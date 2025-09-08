import 'package:flutter/foundation.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/locator.dart';

/// Caches user ID to prevent repeated storage reads and improve performance
class UserIdCache {
  static String? _cachedUserId;
  static DateTime? _cacheTime;
  static const Duration _cacheValidity = Duration(minutes: 30);

  /// Gets user ID from cache or storage with timeout
  static Future<String?> getUserId() async {
    try {
      // Return cached value if still valid
      if (_cachedUserId != null && _cacheTime != null) {
        final timeSinceCache = DateTime.now().difference(_cacheTime!);
        if (timeSinceCache < _cacheValidity) {
          debugPrint(
              "📱 User ID from cache: ${_cachedUserId!.substring(0, 8)}... (${timeSinceCache.inSeconds}s old)");
          return _cachedUserId;
        }
      }

      // Fetch from storage with timeout
      final userId = await getIt<StorageService>()
          .readItem(key: userID)
          .timeout(const Duration(seconds: 3));

      if (userId != null && userId.isNotEmpty) {
        _cachedUserId = userId;
        _cacheTime = DateTime.now();
        debugPrint("📱 User ID cached: ${userId.substring(0, 8)}...");
        return userId;
      } else {
        debugPrint("⚠️ No user ID found in storage");
        return null;
      }
    } catch (e) {
      debugPrint("❌ Error getting user ID: $e");
      return null;
    }
  }

  /// Sets user ID in cache and storage
  static Future<void> setUserId(String userId) async {
    try {
      _cachedUserId = userId;
      _cacheTime = DateTime.now();

      // Also save to storage
      await getIt<StorageService>()
          .storeItem(key: userID, value: userId)
          .timeout(const Duration(seconds: 3));

      debugPrint("📱 User ID set and cached: ${userId.substring(0, 8)}...");
    } catch (e) {
      debugPrint("❌ Error setting user ID: $e");
    }
  }

  /// Clears cached user ID
  static void clearCache() {
    _cachedUserId = null;
    _cacheTime = null;
    debugPrint("🧹 User ID cache cleared");
  }

  /// Gets cache status
  static Map<String, dynamic> getCacheStatus() {
    return {
      'hasCachedUserId': _cachedUserId != null,
      'cacheTime': _cacheTime?.toIso8601String(),
      'isValid': _cacheTime != null &&
          DateTime.now().difference(_cacheTime!) < _cacheValidity,
      'timeSinceCache': _cacheTime != null
          ? DateTime.now().difference(_cacheTime!).inSeconds
          : null,
    };
  }

  /// Forces refresh of cached user ID
  static Future<String?> refreshUserId() async {
    clearCache();
    return await getUserId();
  }
}
