import 'package:flutter/foundation.dart';

/// Manages API calls to prevent duplicate requests and improve performance
class ApiCallManager {
  static final Map<String, Future> _pendingCalls = {};
  static final Map<String, DateTime> _lastCallTime = {};

  /// Prevents duplicate API calls by returning existing pending call or creating new one
  static Future<T> deduplicateCall<T>(
    String key,
    Future<T> Function() call, {
    Duration deduplicationWindow = const Duration(seconds: 5),
  }) async {
    // Check if we have a recent call within the deduplication window
    final lastCall = _lastCallTime[key];
    if (lastCall != null) {
      final timeSinceLastCall = DateTime.now().difference(lastCall);
      if (timeSinceLastCall < deduplicationWindow) {
        debugPrint(
            "🔄 API call deduplicated for key: $key (${timeSinceLastCall.inMilliseconds}ms ago)");
        return _pendingCalls[key] as T;
      }
    }

    // Check if there's already a pending call
    if (_pendingCalls.containsKey(key)) {
      debugPrint("🔄 Returning existing pending call for key: $key");
      return await _pendingCalls[key] as T;
    }

    // Create new call
    debugPrint("🚀 Starting new API call for key: $key");
    final future = call();
    _pendingCalls[key] = future;

    try {
      final result = await future;
      _pendingCalls.remove(key);
      _lastCallTime[key] = DateTime.now();
      debugPrint("✅ API call completed for key: $key");
      return result;
    } catch (e) {
      _pendingCalls.remove(key);
      debugPrint("❌ API call failed for key: $key: $e");
      rethrow;
    }
  }

  /// Clears all pending calls and call history
  static void clearAll() {
    _pendingCalls.clear();
    _lastCallTime.clear();
    debugPrint("🧹 All API call cache cleared");
  }

  /// Clears specific call cache
  static void clearCall(String key) {
    _pendingCalls.remove(key);
    _lastCallTime.remove(key);
    debugPrint("🧹 API call cache cleared for key: $key");
  }

  /// Gets current pending calls count
  static int get pendingCallsCount => _pendingCalls.length;

  /// Gets current cached calls count
  static int get cachedCallsCount => _lastCallTime.length;
}
