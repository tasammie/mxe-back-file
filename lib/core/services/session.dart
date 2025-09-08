// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/core/services/auth-repository.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/core/services/user.service.dart';
// import 'package:mxe_mobile/core/services/encryption-service.dart';
// import 'package:mxe_mobile/core/services/biometrics-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/core/services/app-cache.dart';

// class SessionManager {
//   final StorageService _storage = getIt<StorageService>();
//   final AuthenticationRepository _authRepo = getIt<AuthenticationRepository>();
//   final UserService _userService = getIt<UserService>();
//   final AppCache _appCache = getIt<AppCache>();
//   final EncryptionService _encryption = getIt<EncryptionService>();
//   final BioMetricsService _biometrics = getIt<BioMetricsService>();

//   /// Call this at app launch
//   Future<void> initializeSession() async {
//     final token = await _storage.readItem(key: token);
//     final userJson = await _storage.readItem(key: currentUser);

//     if (token != null && userJson != null) {
//       debugPrint("🟢 Restoring authenticated session...");
//       await _userService.initUserFromLocal();
//     } else {
//       debugPrint("🔴 No session found, user is logged out.");
//       await clearSession(); // Just in case
//     }
//   }

//   /// After successful login
//   Future<void> startSession(Map<String, dynamic> loginResponse) async {
//     debugPrint("✅ Starting new session...");
//     await _authRepo.saveIdAndToken(loginResponse);
//     await _userService.getLocalUser(); // or getUserDetails() from API
//     _userService.resetPasswordRetries(); // optional: reset attempts
//   }

//   /// Hard logout
//   Future<void> logout() async {
//     debugPrint("🚨 Logging out user...");

//     // 1. Clear user credentials
//     _userService.resetAllCredentials();

//     // 2. Clear auth tokens
//     await _authRepo.clearSession();
//     await _storage.deleteItem(key: refreshToken);
//     await _storage.deleteItem(key: currentUser);

//     // 3. Clear sensitive on-device info
//     await _encryption.clearAuthInfo();
//     await _biometrics.clear();

//     // 4. Clear in-memory caches
//     _appCache.resetAllCachedData();

//     debugPrint("🧼 Session cleanup complete.");
//   }

//   /// Clear everything for security
//   Future<void> clearSession() async {
//     await logout();
//     await _storage.deleteAllItems();
//   }

//   /// Utility
//   Future<bool> isAuthenticated() async {
//     final token = await _storage.readItem(key: token);
//     final userId = await _storage.readItem(key: userID);
//     return token != null && userId != null;
//   }

//   UserService get user => _userService;
// }
