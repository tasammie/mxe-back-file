// import 'package:dio/dio.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/foundation.dart';
// import 'package:mxe_mobile/constant/constants.dart';
// import 'package:mxe_mobile/core/services/navigation_service.dart';
// import 'package:mxe_mobile/core/services/web-services/nertwork_config.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// // import 'package:platform_device_id/platform_device_id.dart';

// import '../storage-service.dart';

// Dio connect(
//     {String? useCustomUrl, ResponseType responseType = ResponseType.plain}) {
//   StorageService storageService = getIt<StorageService>();
//   BaseOptions options = BaseOptions(
//       baseUrl: useCustomUrl ?? NetworkConfig.baseUrl,
//       connectTimeout: const Duration(milliseconds: 350000),
//       receiveTimeout: const Duration(milliseconds: 350000),
//       responseType: responseType);
//   Dio dio = Dio(options);
//   dio.interceptors.add(
//     InterceptorsWrapper(
//       onRequest: (options, handler) async {
//         debugPrint("Request to: ${options.uri}");
//         debugPrint("Request body: ${options.data}");

//         String? value = await storageService.readItem(key: token);
//         if (value != null && value.isNotEmpty) {
//           options.headers['Authorization'] = "Bearer $value";
//           debugPrint("✅ Token attached");
//         } else {
//           debugPrint("⚠️ No token found in storage....");
//         }

//         return handler.next(options);
//       },
//       onResponse: (response, handler) {
//         debugPrint("response");
//         return handler.next(response);
//       },
//       onError: (DioError e, handler) async {
//         debugPrint("Error: ${e.response?.statusCode}");
//         debugPrint("Error: ${e.response?.data}");
//         //handles auto-logout when error message contains session expiry desc.
//         if (e.response?.statusCode == 401 &&
//             e.response.toString().contains("Authorization code")) {
//           getIt<NavigationService>()
//               .navigateToAndRemoveUntil(Routes.loginRoute);
//           getIt<StorageService>().deleteItem(key: token);
//           showCustomToast("Session Expired");
//         }
//         return handler.next(e);
//       },
//     ),
//   );

//   return dio;
// }

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/services/navigation_service.dart';
import 'package:mxe_mobile/core/services/web-services/nertwork_config.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import '../storage-service.dart';

Dio connect(
    {String? useCustomUrl, ResponseType responseType = ResponseType.plain}) {
  StorageService storageService = getIt<StorageService>();

  BaseOptions options = BaseOptions(
      baseUrl: useCustomUrl ?? NetworkConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15), // ✅ Reduced from 30s to 15s
      receiveTimeout: const Duration(seconds: 30), // ✅ Reduced from 60s to 30s
      responseType: responseType);

  Dio dio = Dio(options);

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        debugPrint("Request to: ${options.uri}");
        debugPrint("Request body: ${options.data}");

        try {
          // ✅ Add timeout to prevent hanging on token retrieval
          String? value = await storageService
              .readItem(key: token)
              .timeout(const Duration(seconds: 3));
          if (value != null && value.isNotEmpty) {
            options.headers['Authorization'] = "Bearer $value";
            debugPrint("✅ Token attached");
          } else {
            debugPrint("⚠️ No token found in storage");
          }
        } catch (e) {
          debugPrint("❌ Error retrieving token: $e");
          // Continue without token
        }

        return handler.next(options);
      },
      onResponse: (response, handler) {
        debugPrint("response");
        return handler.next(response);
      },
      onError: (DioError e, handler) async {
        debugPrint("Error: ${e.response?.statusCode}");
        debugPrint("Error: ${e.response?.data}");

        // Handle token expiration
        if (e.response?.statusCode == 401) {
          debugPrint("🔐 Session expired - redirecting to login");

          try {
            // ✅ Add timeout to prevent hanging on token deletion
            await getIt<StorageService>()
                .deleteItem(key: token)
                .timeout(const Duration(seconds: 3));
            getIt<NavigationService>()
                .navigateToAndRemoveUntil(Routes.phoneAuthPage);
            showCustomToast("Session expired. Please log in again.");
          } catch (e) {
            debugPrint("❌ Error handling session expiration: $e");
            // Continue with navigation even if token deletion fails
            getIt<NavigationService>()
                .navigateToAndRemoveUntil(Routes.phoneAuthPage);
            showCustomToast("Session expired. Please log in again.");
          }
        }

        return handler.next(e);
      },
    ),
  );

  return dio;
}

// import 'package:dio/dio.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/foundation.dart';
// import 'package:mxe_mobile/constant/constants.dart';
// import 'package:mxe_mobile/core/services/navigation_service.dart';
// import 'package:mxe_mobile/core/services/web-services/nertwork_config.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// // import 'package:platform_device_id/platform_device_id.dart';

// import '../storage-service.dart';

// Dio connect(
//     {String? useCustomUrl, ResponseType responseType = ResponseType.plain}) {
//   StorageService storageService = getIt<StorageService>();
//   BaseOptions options = BaseOptions(
//       baseUrl: useCustomUrl ?? NetworkConfig.baseUrl,
//       connectTimeout: const Duration(milliseconds: 350000),
//       receiveTimeout: const Duration(milliseconds: 350000),
//       responseType: responseType);
//   Dio dio = Dio(options);
//   dio.interceptors.add(
//     InterceptorsWrapper(
//       onRequest: (options, handler) async {
//         debugPrint("Request to: ${options.uri}");
//         debugPrint("Request body: ${options.data}");

//         String? value = await storageService.readItem(key: token);
//         if (value != null && value.isNotEmpty) {
//           options.headers['Authorization'] = "Bearer $value";
//           debugPrint("✅ Token attached");
//         } else {
//           debugPrint("⚠️ No token found in storage....");
//         }

//         return handler.next(options);
//       },
//       onResponse: (response, handler) {
//         debugPrint("response");
//         return handler.next(response);
//       },
//       onError: (DioError e, handler) async {
//         debugPrint("Error: ${e.response?.statusCode}");
//         debugPrint("Error: ${e.response?.data}");
//         //handles auto-logout when error message contains session expiry desc.
//         if (e.response?.statusCode == 401 &&
//             e.response.toString().contains("Authorization code")) {
//           getIt<NavigationService>()
//               .navigateToAndRemoveUntil(Routes.loginRoute);
//           getIt<StorageService>().deleteItem(key: token);
//           showCustomToast("Session Expired");
//         }
//         return handler.next(e);
//       },
//     ),
//   );

//   return dio;
// }
