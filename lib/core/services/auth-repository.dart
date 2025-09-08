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


  Future<void> saveIdAndToken(Map<String, dynamic> map) async {

    // Extract and store user ID
    userId = map['userid'] ??
        map['userId'] ??
        map['id'] ??
        map['data']?['userId'] ??
        map['data']?['userid'];

    if (userId != null && userId!.isNotEmpty) {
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

    // Check multiple possible locations for userId
    userId = map['userid'] ??
        map['userId'] ??
        map['id'] ??
        map['data']?['userId'] ??
        map['data']?['userid'] ??
        map['data']?['id'];

    if (userId != null && userId!.isNotEmpty) {
      await storageService.storeItem(key: userID, value: userId);

      //  storage
      final storedUserId = await storageService.readItem(key: userID);
      // debugPrint("📥 Confirmed stored User ID: $storedUserId");
    } else {
    
      if (map.containsKey('data')) {
        debugPrint("🔍 Data keys: ${(map['data'] as Map).keys.toList()}");
      }
    }
  }

  Future<String?> getUserId() async {
    try {
      userId = await storageService
          .readItem(key: userID)
          .timeout(const Duration(seconds: 3));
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
   
    return isValid;
  }

  Future<void> clearSession() async {
    debugPrint(" Clearing authentication session...");

    try {
      await storageService.deleteItem(key: userID);

      await storageService.deleteItem(key: token);

    } catch (e) {
      debugPrint("❌ Error clearing session: $e");
      // Don't throw - let logout continue
    }
  }
}
