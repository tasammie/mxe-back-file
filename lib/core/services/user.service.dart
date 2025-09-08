

import 'package:flutter/material.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/model/request/auth.dart';
import 'package:mxe_mobile/core/model/user-response.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/locator.dart';

final uService = getIt<UserService>();

class UserService {
  String defaultCurrency = "NGN";
  late Locale myLocale;
  ValueNotifier<User> userCredentials = ValueNotifier(User());

  num get passwordRetries => userCredentials.value.passwordRetries ?? 5;
  StorageService storageService = getIt<StorageService>();
  bool get isLoggedIn => userCredentials.value.id != null;
  String? code;

  // Get the user object
  getLocalUser({User? user}) async {
    if (user != null) {
      userCredentials.value = user;
    } else {
      try {
        final userVal = await storageService
            .readItem(key: currentUser)
            .timeout(const Duration(seconds: 3));
        if (userVal != null) {
          User? response = userOnlyModelFromJson(userVal);
          userCredentials.value = response;
        }
      } catch (e) {
        debugPrint("❌ Error loading local user: $e");
        // Don't crash - continue with empty user
      }
    }
  }

  // ✅ FIXED: Load user from local storage with timeout
  initUserFromLocal() async {
    try {
      debugPrint("📱 Loading user from local storage...");

      // ✅ Add timeout to prevent hanging
      final userVal = await storageService
          .readItem(key: currentUser)
          .timeout(const Duration(seconds: 3));

      if (userVal != null) {
        debugPrint("📱 Found stored user data: $userVal");
        userCredentials.value = userOnlyModelFromJson(userVal);
        debugPrint(
            "📱 Loaded user passwordRetries: ${userCredentials.value.passwordRetries}");
      } else {
        debugPrint("📱 No stored user data found");
      }
    } catch (e) {
      debugPrint("❌ Error loading user from local storage: $e");
      // Don't crash - continue with empty user
    }
  }

  resetAllCredentials() {
    storageService.deleteItem(key: currentUser);
    storageService.deleteItem(key: token);
    userCredentials.value = User();
  }


  void decreasePasswordRetries() {
    final currentUser = userCredentials.value;
    final currentRetries = currentUser.passwordRetries ?? 5;


    if (currentRetries > 0) {
      final updatedUser = currentUser.copyWith(
        passwordRetries: currentRetries - 1,
      );

      userCredentials.value = updatedUser;
      saveUserToLocal();

      debugPrint("🔐 Password retries decreased to: ${currentRetries - 1}");
    } else {
      debugPrint("⚠️ Cannot decrease - already at 0 retries");
    }
  }

  /// NEW: Reset password retries (call after successful login)
  void resetPasswordRetries() {
    final currentUser = userCredentials.value;
    final updatedUser = currentUser.copyWith(passwordRetries: 5);

    userCredentials.value = updatedUser;
    saveUserToLocal();

 
  }

  /// NEW: Save user to local storage
  void saveUserToLocal() {
    try {
      final userJson = userOnlyModelToJson(userCredentials.value);
      storageService
          .storeItem(key: currentUser, value: userJson)
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint("⚠️ Failed to save user to storage: $e");
    }
  }

  /// NEW: Check if user is locked out
  bool get isLockedOut => passwordRetries <= 0;

  /// For password reset
  String? authProcessEmail;
  String? authCreatePin;
  String? accountDeletionReason;

  /// For signup process
  SignUpRequest? signUpRequest;

  /// For transactions
  String? transactionPin;
}
