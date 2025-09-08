// import 'dart:convert';

// import 'package:flutter/cupertino.dart' hide Key;
// import 'package:mxe_mobile/constant/constants.dart';
// import 'package:mxe_mobile/core/model/on-device-auth-info.dart';
// import 'package:mxe_mobile/core/services/app-cache.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/locator.dart';

// final encryptionService = getIt<EncryptionService>();

// class EncryptionService {
//   final storageService = getIt<StorageService>();
//   String? onDeviceAuthData;

//   ValueNotifier<bool> get hasEncryptedData =>
//       ValueNotifier(onDeviceAuthData != null && onDeviceAuthData!.isNotEmpty);

//   bool? get hasEncryptedPassword =>
//       onDeviceAuthData != null && onDeviceAuthData!.isNotEmpty;
//   OnDeviceAuthInfo? authInfo;

//   initEncryptionService() async {
//     // storageService.deleteItem(key: encryptAuthInfo);
//     onDeviceAuthData = await storageService.readItem(key: encryptAuthInfo);
//     debugPrint("init encryption $onDeviceAuthData");
//     if (onDeviceAuthData != null && onDeviceAuthData!.trim().isNotEmpty) {
//       try {
//         // authInfo = OnDeviceAuthInfo.fromMap(jsonDecode(onDeviceAuthData ?? ""));
//         OnDeviceAuthInfo parseAuthInfo(String data) {
//   return OnDeviceAuthInfo.fromMap(jsonDecode(data));
// }

//         getIt<AppCache>().cachedAuthInfo = authInfo;
//       } catch (e) {
//         storageService.deleteItem(key: encryptAuthInfo);
//         return;
//       }
//     }
//   }

//   saveAuthInfo({OnDeviceAuthInfo? info}) async {
//     print("saving authenticaton info ${info?.toMap().toString()}");
//     storageService.storeItem(
//         key: encryptAuthInfo, value: jsonEncode(info?.toMap()));
//     await initEncryptionService();
//   }

//   deletePasswordEncryption() {
//     storageService.deleteItem(key: encryptAuthInfo);
//   }

//   Future<void> clearAuthInfo() async {
//   await storageService.deleteItem(key: encryptAuthInfo);
//   onDeviceAuthData = null;
//   authInfo = null;
//   getIt<AppCache>().cachedAuthInfo = null;
//   debugPrint("🗑️ Encryption data cleared.");
// }

// }

// import 'dart:convert';
// import 'package:flutter/cupertino.dart' hide Key;
// import 'package:flutter/foundation.dart'; // Import for compute
// import 'package:mxe_mobile/constant/constants.dart';
// import 'package:mxe_mobile/core/model/on-device-auth-info.dart';
// import 'package:mxe_mobile/core/services/app-cache.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/locator.dart';

// // final encryptionService = getIt<EncryptionService>();

// // This function needs to be a top-level function or a static method
// // so it can be executed in a separate isolate by 'compute'.
// OnDeviceAuthInfo _parseAuthInfoInBackground(String data) {
//   return OnDeviceAuthInfo.fromMap(jsonDecode(data));
// }

// class EncryptionService {
//   final storageService = getIt<StorageService>();
//   String? onDeviceAuthData;

//   ValueNotifier<bool> get hasEncryptedData =>
//       ValueNotifier(onDeviceAuthData != null && onDeviceAuthData!.isNotEmpty);

//   bool? get hasEncryptedPassword =>
//       onDeviceAuthData != null && onDeviceAuthData!.isNotEmpty;
//   OnDeviceAuthInfo? authInfo;

//   initEncryptionService() async {
//     onDeviceAuthData = await storageService.readItem(key: encryptAuthInfo);
//     debugPrint("init encryption $onDeviceAuthData");
//     if (onDeviceAuthData != null && onDeviceAuthData!.trim().isNotEmpty) {
//       try {
//         // --- THE FIX: Use compute for JSON decoding ---
//         authInfo = await compute(_parseAuthInfoInBackground, onDeviceAuthData!);
//         // Ensure you are assigning the parsed info!
//         // The original commented out line would've been the target for the fix.

//         getIt<AppCache>().cachedAuthInfo = authInfo;
//       } catch (e, stack) {
//         // Added stack for better debugging
//         debugPrint("❌ Error parsing encrypted auth info: $e\n$stack");
//         storageService.deleteItem(key: encryptAuthInfo);
//         authInfo = null; // Clear authInfo on error
//         return;
//       }
//     }
//   }

//   saveAuthInfo({OnDeviceAuthInfo? info}) async {
//     print("saving authenticaton info ${info?.toMap().toString()}");
//     // jsonEncode is also synchronous, but usually the info is small when saving.
//     // If info is very large, consider compute for jsonEncode too, though less common.
//     await storageService.storeItem(
//         key: encryptAuthInfo, value: jsonEncode(info?.toMap()));
//     await initEncryptionService(); // Re-initialize after saving
//   }

//   deletePasswordEncryption() async {
//     // Make it async since storageService.deleteItem is async
//     await storageService.deleteItem(key: encryptAuthInfo);
//   }

//   Future<void> clearAuthInfo() async {
//     await storageService.deleteItem(key: encryptAuthInfo);
//     onDeviceAuthData = null;
//     authInfo = null;
//     getIt<AppCache>().cachedAuthInfo = null;
//     debugPrint("🗑️ Encryption data cleared.");
//   }
// }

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
      debugPrint("🔐 Quick encryption init...");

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
      debugPrint("💾 Saving auth info...");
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
