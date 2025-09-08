import 'package:flutter/material.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/core/services/firebase-service.dart';

class AuthenticationRepository {
  final StorageService storageService;
  AuthenticationRepository(this.storageService);
  String? phone;
  String? userId;

  /// Saves user ID and token if they exist in the map
  // Future<void> saveIdAndToken(Map<String, dynamic> map) async {
  //   // debugPrint("🔐 saveIdAndToken called with map: $map");

  //   // Extract and store user ID
  //   userId = map['userid'] ??
  //       map['userId'] ??
  //       map['id'] ??
  //       map['data']?['userId'] ??
  //       map['data']?['userid'];
  //   if (userId != null && userId!.isNotEmpty) {
  //     debugPrint("✅ Storing User ID: $userId");
  //     await storageService.storeItem(key: userID, value: userId);
  //   } else {
  //     // debugPrint("⚠️ User ID missing or invalid in response.");
  //   }

  //   // Extract and store token - check multiple locations
  //   final userToken = map['token'] ??
  //       map['authToken'] ??
  //       map['access_token'] ??
  //       map['data']?['token'] ??
  //       map['data']?['authToken'] ??
  //       map['data']?['access_token'];

  //   if (userToken != null && userToken.toString().isNotEmpty) {
  //     // debugPrint("✅ Storing Token: $userToken");
  //     await storageService.storeItem(key: token, value: userToken.toString());
  //   } else {
  //     debugPrint(
  //         "⚠️ Token missing or empty in response - this is expected during login step.");
  //   }

  //   // Confirm storage
  //   final storedUserId = await storageService.readItem(key: userID);
  //   final storedToken = await storageService.readItem(key: token);
  //   // debugPrint(
  //   //     "📥 Retrieved from storage → User ID: $storedUserId | Token: ${storedToken ?? 'null'}");
  // }

  Future<void> saveIdAndToken(Map<String, dynamic> map) async {
    debugPrint("🔐 saveIdAndToken called with keys: ${map.keys.toList()}");

    // Extract and store user ID
    userId = map['userid'] ??
        map['userId'] ??
        map['id'] ??
        map['data']?['userId'] ??
        map['data']?['userid'];

    if (userId != null && userId!.isNotEmpty) {
      debugPrint("✅ Storing User ID: $userId");
      await storageService.storeItem(key: userID, value: userId);
    }

    // ENHANCED token extraction - check multiple locations and formats
    String? userToken;

    // Method 1: Direct token fields
    userToken = map['token'] as String? ??
        map['authToken'] as String? ??
        map['access_token'] as String? ??
        map['accessToken'] as String?;

    // Method 2: From data object
    if (userToken == null && map['data'] is Map<String, dynamic>) {
      final dataMap = map['data'] as Map<String, dynamic>;
      userToken = dataMap['token'] as String? ??
          dataMap['authToken'] as String? ??
          dataMap['access_token'] as String? ??
          dataMap['accessToken'] as String?;
    }

    // Method 3: String parsing (for cases like your OTP response)
    if (userToken == null) {
      final mapString = map.toString();
      final tokenMatch = RegExp(r'"token":"([^"]+)"').firstMatch(mapString);
      if (tokenMatch != null) {
        userToken = tokenMatch.group(1);
        debugPrint(
            "✅ Extracted token via regex: ${userToken?.substring(0, 20)}...");
      }
    }

    if (userToken != null && userToken.isNotEmpty) {
      debugPrint("✅ Storing Token: ${userToken.substring(0, 20)}...");
      await storageService.storeItem(key: token, value: userToken);

      // VERIFY storage worked
      final verification = await storageService.readItem(key: token);
      if (verification == userToken) {
        debugPrint("🎉 Token storage verified successfully!");
      } else {
        debugPrint("❌ Token storage verification failed!");
      }
    } else {
      debugPrint("⚠️ No token found in response");
      debugPrint("📋 Available map structure: $map");
    }

    // ✅ Register FCM token after successful authentication
    _registerFCMTokenAfterAuth();
  }

  /// Register FCM token after user authentication
  Future<void> _registerFCMTokenAfterAuth() async {
    try {
      debugPrint("🔔 Registering FCM token after authentication...");

      // Get Firebase service and register token
      final firebaseService = getIt<FirebaseService>();
      await firebaseService.registerToken();
      debugPrint("✅ FCM token registered after authentication");
    } catch (e) {
      debugPrint("❌ FCM token registration failed: $e");
    }
  }

  /// Saves only the user ID when token isn't expected (login step)
  Future<void> saveIdOnly(Map<String, dynamic> map) async {
    // debugPrint("💾 saveIdOnly called with map: $map");

    // Check multiple possible locations for userId
    userId = map['userid'] ??
        map['userId'] ??
        map['id'] ??
        map['data']?['userId'] ??
        map['data']?['userid'] ??
        map['data']?['id'];

    if (userId != null && userId!.isNotEmpty) {
      // debugPrint("✅ Saving only User ID: $userId");
      await storageService.storeItem(key: userID, value: userId);

      // Confirm storage
      final storedUserId = await storageService.readItem(key: userID);
      // debugPrint("📥 Confirmed stored User ID: $storedUserId");
    } else {
      debugPrint("⚠️ No valid User ID to save.");
      debugPrint("🔍 Available keys in response: ${map.keys.toList()}");
      if (map.containsKey('data')) {
        debugPrint("🔍 Data keys: ${(map['data'] as Map).keys.toList()}");
      }
    }
  }

  /// ✅ FIXED: Retrieves the user ID from storage with timeout
  Future<String?> getUserId() async {
    try {
      // ✅ Add timeout to prevent hanging
      userId = await storageService
          .readItem(key: userID)
          .timeout(const Duration(seconds: 3));
      debugPrint("📤 getUserId: $userId");
      return userId;
    } catch (e) {
      debugPrint("❌ Error getting user ID: $e");
      return null;
    }
  }

  /// Retrieves the stored token - FIXED VERSION
  Future<String?> getUserToken() async {
    try {
      final userToken = await storageService.readItem(key: token);
      if (userToken == null || userToken.isEmpty) {
        debugPrint("⚠️ No token found in storage");
        return null;
      }

      // Fixed the substring issue
      final tokenPreview = userToken.length > 20
          ? userToken.substring(0, 20) + "..."
          : userToken;

      // debugPrint("📤 getUserToken: $tokenPreview");
      return userToken;
    } catch (e) {
      debugPrint("❌ Error retrieving token: $e");
      return null;
    }
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final userToken = await getUserToken();
    final id = await getUserId();
    bool isValid = userToken != null &&
        userToken.isNotEmpty &&
        id != null &&
        id.isNotEmpty;
    debugPrint(
        "🔒 Authentication check: ${isValid ? 'Authenticated ✅' : 'Not authenticated ❌'}");
    return isValid;
  }

  /// Clears stored session information
  // Future<void> clearSession() async {
  //   debugPrint("🔓 Clearing all authentication data...");
  //   await storageService.deleteItem(key: userID);
  //   await storageService.deleteItem(key: token);
  //   debugPrint("🗑️ Auth session cleared.");
  // }
  Future<void> clearSession() async {
    debugPrint("🔓 Clearing authentication session...");

    try {
      await storageService.deleteItem(key: userID);
      debugPrint("✅ User ID cleared");

      await storageService.deleteItem(key: token);
      debugPrint("✅ Token cleared");

      debugPrint("🗑️ Authentication session cleared successfully");
    } catch (e) {
      debugPrint("❌ Error clearing session: $e");
      // Don't throw - let logout continue
    }
  }
}

// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/constant/constants.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';

// // 1. ENHANCED AUTHENTICATION REPOSITORY WITH AUTO-RECOVERY
// class AuthenticationRepository {
//   final StorageService storageService;
//   AuthenticationRepository(this.storageService);

//   String? phone;
//   String? userId;
//   String? cachedToken; // In-memory cache

//   // 🔧 ENHANCED TOKEN RETRIEVAL WITH FALLBACK
//   Future<String?> getUserToken() async {
//     try {
//       // Check memory cache first (fastest)
//       if (cachedToken != null && cachedToken!.isNotEmpty) {
//         return cachedToken;
//       }

//       // Check secure storage
//       final userToken = await storageService.readItem(key: token);
//       if (userToken != null && userToken.isNotEmpty) {
//         cachedToken = userToken; // Cache it
//         return userToken;
//       }

//       debugPrint("⚠️ No token found in storage");
//       return null;
//     } catch (e) {
//       debugPrint("❌ Error retrieving token: $e");
//       return null;
//     }
//   }

//   // 🔧 ENHANCED TOKEN SAVING WITH VERIFICATION
//   Future<void> saveIdAndToken(Map<String, dynamic> map) async {
//     debugPrint("🔐 saveIdAndToken called with map keys: ${map.keys.toList()}");

//     // Save User ID
//     userId = map['userid'] ??
//         map['userId'] ??
//         map['id'] ??
//         map['data']?['userId'] ??
//         map['data']?['userid'];

//     if (userId != null && userId!.isNotEmpty) {
//       await storageService.storeItem(key: userID, value: userId);
//       debugPrint("✅ User ID saved: $userId");
//     }

//     // Save Token with multiple fallbacks
//     final userToken = map['token'] ??
//         map['authToken'] ??
//         map['access_token'] ??
//         map['accessToken'] ??
//         map['data']?['token'] ??
//         map['data']?['authToken'] ??
//         map['data']?['access_token'];

//     if (userToken != null && userToken.toString().isNotEmpty) {
//       final tokenString = userToken.toString();

//       // Save to storage
//       await storageService.storeItem(key: token, value: tokenString);

//       // Cache in memory
//       cachedToken = tokenString;

//       // VERIFY SAVE WORKED
//       await _verifyTokenSave(tokenString);

//       debugPrint("✅ Token saved and verified successfully");
//     } else {
//       debugPrint("⚠️ No token found in response");
//     }
//   }

//   // 🔧 VERIFY TOKEN WAS ACTUALLY SAVED
//   Future<void> _verifyTokenSave(String expectedToken) async {
//     final savedToken = await storageService.readItem(key: token);
//     if (savedToken != expectedToken) {
//       debugPrint("❌ Token save verification failed - retrying...");

//       // Retry save
//       await storageService.storeItem(key: token, value: expectedToken);

//       // Verify again
//       final retrySavedToken = await storageService.readItem(key: token);
//       if (retrySavedToken == expectedToken) {
//         debugPrint("✅ Token save retry successful");
//       } else {
//         debugPrint("❌ Token save retry failed - storage issue!");
//       }
//     }
//   }

//   // 🔧 ENHANCED AUTHENTICATION CHECK
//   Future<bool> isAuthenticated() async {
//     final userToken = await getUserToken();
//     final id = await getUserId();

//     final isValid = userToken != null &&
//         userToken.isNotEmpty &&
//         id != null &&
//         id.isNotEmpty;

//     debugPrint("🔒 Auth check: ${isValid ? 'Valid ✅' : 'Invalid ❌'}");
//     if (!isValid) {
//       debugPrint("🔍 Token: ${userToken ?? 'NULL'}, ID: ${id ?? 'NULL'}");
//     }

//     return isValid;
//   }

//   // 🔧 CLEAR CACHED TOKEN
//   Future<void> clearSession() async {
//     cachedToken = null; // Clear cache
//     await storageService.deleteItem(key: userID);
//     await storageService.deleteItem(key: token);
//     debugPrint("🗑️ Session cleared completely");
//   }

//   Future<String?> getUserId() async {
//     userId = await storageService.readItem(key: userID);
//     return userId;
//   }

//   Future<void> saveIdOnly(Map<String, dynamic> map) async {
//     userId = map['userid'] ??
//         map['userId'] ??
//         map['id'] ??
//         map['data']?['userId'] ??
//         map['data']?['userid'];

//     if (userId != null && userId!.isNotEmpty) {
//       await storageService.storeItem(key: userID, value: userId);
//       debugPrint("✅ User ID only saved: $userId");
//     }
//   }
// }
