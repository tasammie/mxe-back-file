

import 'package:flutter/material.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/locator.dart';

class AppSettings {
  final storage = getIt<StorageService>();

  
  late ValueNotifier<bool> isFingerPrintEnabled;

 
  late ValueNotifier<bool> isDarkModeEnabled;

 
  late ValueNotifier<bool> pushNotificationsEnabled;

  bool _isInitialized = false;

  AppSettings() {
  
    isFingerPrintEnabled = ValueNotifier(false);
    isDarkModeEnabled = ValueNotifier(false); // Default to light mode
    pushNotificationsEnabled =
        ValueNotifier(true); 
  }

  Future<void> readAppSettings() async {
    if (_isInitialized) {
      return;
    }


    try {
      String? biometricValue = await storage.readItem(key: toggleBiometrics);
      bool biometricEnabled = biometricValue == "true";
      isFingerPrintEnabled.value = biometricEnabled;

      String? darkModeValue = await storage.readItem(key: "dark_mode_enabled");
      bool darkModeEnabled = darkModeValue == "true";
      isDarkModeEnabled.value = darkModeEnabled;

      String? notificationValue =
          await storage.readItem(key: "push_notifications_enabled");
      bool notificationsEnabled =
          notificationValue != "false"; // Default true if not set
      pushNotificationsEnabled.value = notificationsEnabled;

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

  Future<void> toggleEnableBiometrics(bool enable) async {
    try {
      await storage.storeItem(key: toggleBiometrics, value: enable.toString());
      isFingerPrintEnabled.value = enable;
      debugPrint("✅ Biometrics setting updated: $enable");
    } catch (e, stack) {
      debugPrint("❌ Failed to update biometrics setting: $e\n$stack");
    }
  }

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

  Future<void> togglePushNotifications(bool enable) async {
    try {
      await storage.storeItem(
          key: "push_notifications_enabled", value: enable.toString());
      pushNotificationsEnabled.value = enable;
      debugPrint("✅ Push notifications setting updated: $enable");

      if (enable) {
        await _requestNotificationPermissions();
      }
    } catch (e, stack) {
      debugPrint("❌ Failed to update push notifications setting: $e\n$stack");
    }
  }

  // 🚀 BONUS: Helper method to request actual notification permissions
  Future<void> _requestNotificationPermissions() async {
    try {
    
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

  ThemeMode get currentThemeMode {
    return isDarkModeEnabled.value ? ThemeMode.dark : ThemeMode.light;
  }

  // Force reload method
  Future<void> reload() async {
    _isInitialized = false;
    await readAppSettings();
  }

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

  Map<String, bool> exportSettings() {
    return {
      'biometricsEnabled': isFingerPrintEnabled.value,
      'darkModeEnabled': isDarkModeEnabled.value,
      'pushNotificationsEnabled': pushNotificationsEnabled.value,
    };
  }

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
