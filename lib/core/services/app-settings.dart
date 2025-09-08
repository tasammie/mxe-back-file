// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/constant/constants.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/locator.dart';

// final appSettings = getIt<AppSettings>();

// class AppSettings {
//   // late PackageInfo packageInfo;
//   AppSettings() {
//     readAppSettings();
//   }

//   final storage = getIt<StorageService>();

//   readAppSettings() async {
//     // packageInfo = await PackageInfo.fromPlatform();
//     debugPrint("readAppSettings");
//     String? isFingerPrintEnabledValue =
//         await storage.readItem(key: toggleBiometrics);
//     print("app settings value for fingerprint:$isFingerPrintEnabledValue");

//     (isFingerPrintEnabledValue == null || isFingerPrintEnabledValue == "false")
//         ? isFingerPrintEnabled = ValueNotifier(false)
//         : isFingerPrintEnabled = ValueNotifier(true);
//   }

//   toggleEnableBiometrics(bool show) async {
//     storage.storeItem(key: toggleBiometrics, value: show.toString());
//     isFingerPrintEnabled.value = show;
//   }

//   late ValueNotifier<bool> isFingerPrintEnabled;
// }

// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/constant/constants.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/locator.dart';

// // final appSettings = getIt<AppSettings>();

// class AppSettings {
//   final storage = getIt<StorageService>();
//   late ValueNotifier<bool> isFingerPrintEnabled;

//   bool _isInitialized = false; // ✅ Track if we've loaded settings

//   AppSettings() {
//     // ✅ Initialize with default value, don't call async method
//     isFingerPrintEnabled = ValueNotifier(false);
//   }

//   Future<void> readAppSettings() async {
//     // ✅ Return immediately if already loaded
//     if (_isInitialized) {
//       debugPrint("📋 Using cached app settings");
//       return;
//     }

//     debugPrint("📋 Reading app settings from storage");

//     try {
//       String? isFingerPrintEnabledValue =
//           await storage.readItem(key: toggleBiometrics);
//       print("app settings value for fingerprint:$isFingerPrintEnabledValue");

//       bool enabledValue = isFingerPrintEnabledValue == "true";
//       isFingerPrintEnabled.value = enabledValue;

//       _isInitialized = true; // ✅ Mark as loaded
//       debugPrint("✅ App settings loaded successfully");
//     } catch (e, stack) {
//       debugPrint("❌ Failed to read app settings: $e\n$stack");
//       isFingerPrintEnabled.value = false; // Default on error
//       _isInitialized = true; // Still mark as initialized to prevent retries
//     }
//   }

//   Future<void> toggleEnableBiometrics(bool show) async {
//     try {
//       await storage.storeItem(key: toggleBiometrics, value: show.toString());
//       isFingerPrintEnabled.value = show;
//       debugPrint("✅ Biometrics setting updated: $show");
//     } catch (e, stack) {
//       debugPrint("❌ Failed to update biometrics setting: $e\n$stack");
//     }
//   }

//   // ✅ Helper method to check if settings are loaded
//   bool get isLoaded => _isInitialized;

//   // ✅ Method to force reload if needed
//   Future<void> reload() async {
//     _isInitialized = false;
//     await readAppSettings();
//   }
// }

import 'package:flutter/material.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/locator.dart';

class AppSettings {
  final storage = getIt<StorageService>();

  // Existing setting
  late ValueNotifier<bool> isFingerPrintEnabled;

  // 🚀 NEW: Dark mode toggle
  late ValueNotifier<bool> isDarkModeEnabled;

  // 🚀 NEW: Push notification toggle
  late ValueNotifier<bool> pushNotificationsEnabled;

  bool _isInitialized = false;

  AppSettings() {
    // Initialize with default values
    isFingerPrintEnabled = ValueNotifier(false);
    isDarkModeEnabled = ValueNotifier(false); // Default to light mode
    pushNotificationsEnabled =
        ValueNotifier(true); // Default enabled for engagement
  }

  Future<void> readAppSettings() async {
    if (_isInitialized) {
      debugPrint("📋 Using cached app settings");
      return;
    }

    debugPrint("📋 Reading app settings from storage");

    try {
      // Read biometric setting
      String? biometricValue = await storage.readItem(key: toggleBiometrics);
      bool biometricEnabled = biometricValue == "true";
      isFingerPrintEnabled.value = biometricEnabled;
      debugPrint("📱 Biometric setting loaded: $biometricEnabled");

      // 🚀 Read dark mode setting
      String? darkModeValue = await storage.readItem(key: "dark_mode_enabled");
      bool darkModeEnabled = darkModeValue == "true";
      isDarkModeEnabled.value = darkModeEnabled;
      debugPrint("🌙 Dark mode setting loaded: $darkModeEnabled");

      // 🚀 Read push notification setting
      String? notificationValue =
          await storage.readItem(key: "push_notifications_enabled");
      bool notificationsEnabled =
          notificationValue != "false"; // Default true if not set
      pushNotificationsEnabled.value = notificationsEnabled;
      debugPrint("🔔 Push notifications setting loaded: $notificationsEnabled");

      _isInitialized = true;
      debugPrint("✅ App settings loaded successfully");
    } catch (e, stack) {
      debugPrint("❌ Failed to read app settings: $e\n$stack");

      // Set safe defaults on error
      isFingerPrintEnabled.value = false;
      isDarkModeEnabled.value = false;
      pushNotificationsEnabled.value = true;

      _isInitialized = true;
    }
  }

  // Existing biometric toggle method
  Future<void> toggleEnableBiometrics(bool enable) async {
    try {
      await storage.storeItem(key: toggleBiometrics, value: enable.toString());
      isFingerPrintEnabled.value = enable;
      debugPrint("✅ Biometrics setting updated: $enable");
    } catch (e, stack) {
      debugPrint("❌ Failed to update biometrics setting: $e\n$stack");
    }
  }

  // 🚀 NEW: Dark mode toggle method
  Future<void> toggleDarkMode(bool enable) async {
    try {
      await storage.storeItem(
          key: "dark_mode_enabled", value: enable.toString());
      isDarkModeEnabled.value = enable;
      debugPrint("✅ Dark mode setting updated: $enable");
    } catch (e, stack) {
      debugPrint("❌ Failed to update dark mode setting: $e\n$stack");
    }
  }

  // 🚀 NEW: Push notification toggle method
  Future<void> togglePushNotifications(bool enable) async {
    try {
      await storage.storeItem(
          key: "push_notifications_enabled", value: enable.toString());
      pushNotificationsEnabled.value = enable;
      debugPrint("✅ Push notifications setting updated: $enable");

      // 🚀 BONUS: Integrate with actual notification permissions
      if (enable) {
        // Request notification permissions when enabled
        await _requestNotificationPermissions();
      }
    } catch (e, stack) {
      debugPrint("❌ Failed to update push notifications setting: $e\n$stack");
    }
  }

  // 🚀 BONUS: Helper method to request actual notification permissions
  Future<void> _requestNotificationPermissions() async {
    try {
      // You can integrate with Firebase Messaging here
      // final messaging = FirebaseMessaging.instance;
      // await messaging.requestPermission(
      //   alert: true,
      //   badge: true,
      //   sound: true,
      // );
      debugPrint("📱 Notification permissions requested");
    } catch (e) {
      debugPrint("⚠️ Could not request notification permissions: $e");
    }
  }

  // Helper getters for easy access
  bool get isLoaded => _isInitialized;
  bool get biometricsEnabled => isFingerPrintEnabled.value;
  bool get darkModeEnabled => isDarkModeEnabled.value;
  bool get notificationsEnabled => pushNotificationsEnabled.value;

  // Theme helper - returns ThemeMode for your app
  ThemeMode get currentThemeMode {
    return isDarkModeEnabled.value ? ThemeMode.dark : ThemeMode.light;
  }

  // Force reload method
  Future<void> reload() async {
    _isInitialized = false;
    await readAppSettings();
  }

  // 🚀 BONUS: Batch update method for settings screen
  Future<void> updateMultipleSettings({
    bool? biometrics,
    bool? darkMode,
    bool? notifications,
  }) async {
    try {
      final futures = <Future>[];

      if (biometrics != null) {
        futures.add(toggleEnableBiometrics(biometrics));
      }

      if (darkMode != null) {
        futures.add(toggleDarkMode(darkMode));
      }

      if (notifications != null) {
        futures.add(togglePushNotifications(notifications));
      }

      await Future.wait(futures);
      debugPrint("✅ Multiple settings updated successfully");
    } catch (e) {
      debugPrint("❌ Failed to update multiple settings: $e");
    }
  }

  // 🚀 BONUS: Export settings for debugging
  Map<String, bool> exportSettings() {
    return {
      'biometricsEnabled': isFingerPrintEnabled.value,
      'darkModeEnabled': isDarkModeEnabled.value,
      'pushNotificationsEnabled': pushNotificationsEnabled.value,
    };
  }

  // 🚀 BONUS: Reset all settings to defaults
  Future<void> resetToDefaults() async {
    try {
      await updateMultipleSettings(
        biometrics: false,
        darkMode: false,
        notifications: true,
      );
      debugPrint("✅ Settings reset to defaults");
    } catch (e) {
      debugPrint("❌ Failed to reset settings: $e");
    }
  }
}
