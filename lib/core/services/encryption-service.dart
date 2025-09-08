

import 'dart:convert';
import 'package:flutter/cupertino.dart' hide Key;
import 'package:flutter/foundation.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/model/on-device-auth-info.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/locator.dart';

// Top-level function for compute
OnDeviceAuthInfo _parseAuthInfoBackground(String data) {
  return OnDeviceAuthInfo.fromMap(jsonDecode(data));
}

class EncryptionService {
  final storageService = getIt<StorageService>();
  String? onDeviceAuthData;
  OnDeviceAuthInfo? authInfo;
  bool _isInitialized = false;

  ValueNotifier<bool> get hasEncryptedData =>
      ValueNotifier(onDeviceAuthData != null && onDeviceAuthData!.isNotEmpty);

  bool? get hasEncryptedPassword =>
      onDeviceAuthData != null && onDeviceAuthData!.isNotEmpty;

  // ✅ FAST initialization - only read from storage
  Future<void> initEncryptionService() async {
    if (_isInitialized) return;

    try {

      // ✅ Just read the data - don't parse it yet
      onDeviceAuthData = await storageService.readItem(key: encryptAuthInfo);

      if (onDeviceAuthData?.isNotEmpty == true) {
        // ✅ Parse in background - don't block
        _parseAuthInfoInBackground();
      }

      _isInitialized = true;
      debugPrint("✅ Encryption service initialized quickly");
    } catch (e, stack) {
      debugPrint("❌ Encryption init failed: $e\n$stack");
      // Clear corrupted data
      await storageService.deleteItem(key: encryptAuthInfo);
      onDeviceAuthData = null;
      authInfo = null;
    }
  }

  // ✅ Parse authentication info in background
  void _parseAuthInfoInBackground() {
    Future(() async {
      try {
        if (onDeviceAuthData?.isNotEmpty == true) {
          // Use compute for heavy JSON parsing
          authInfo = await compute(_parseAuthInfoBackground, onDeviceAuthData!);
          getIt<AppCache>().cachedAuthInfo = authInfo;
          debugPrint("✅ Auth info parsed in background");
        }
      } catch (e) {
        debugPrint("❌ Background auth parsing failed: $e");
        // Clear corrupted data
        await clearAuthInfo();
      }
    });
  }

  // Save method with error handling
  saveAuthInfo({OnDeviceAuthInfo? info}) async {
    try {
      await storageService.storeItem(
          key: encryptAuthInfo, value: jsonEncode(info?.toMap()));

      // Update in-memory data
      onDeviceAuthData = jsonEncode(info?.toMap());
      authInfo = info;
      getIt<AppCache>().cachedAuthInfo = info;
    } catch (e) {
      debugPrint("❌ Failed to save auth info: $e");
      rethrow;
    }
  }

  Future<void> deletePasswordEncryption() async {
    await storageService.deleteItem(key: encryptAuthInfo);
  }

  Future<void> clearAuthInfo() async {
    await storageService.deleteItem(key: encryptAuthInfo);
    onDeviceAuthData = null;
    authInfo = null;
    getIt<AppCache>().cachedAuthInfo = null;
    _isInitialized = false;
    debugPrint("🗑️ Encryption data cleared");
  }
}
