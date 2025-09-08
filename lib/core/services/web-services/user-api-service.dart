import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mxe_mobile/constant/api-routes.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/model/notification-reponse.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/model/user-response.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/utils/network_exception.dart';
import 'package:mxe_mobile/utils/result-model-isolate.dart';

import '../storage-service.dart';
import '../user.service.dart';
import 'base-api.dart';

class UserApiService {
  final AuthenticationRepository authenticationRepository;
  UserApiService({required this.authenticationRepository});
  // final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  StorageService storageService = getIt<StorageService>();
  UserService userService = getIt<UserService>();
  AppCache cache = getIt<AppCache>();

  Future<void> storeUser(Response response) async {
    try {
      // debugPrint("store user");

      // Check if response.data is null
      if (response.data == null) {
        debugPrint("Cannot store user: Response data is null");
        return;
      }
      // Parse response data
      GetUserResponse res = userResModelFromJson(response.data);
      // debugPrint("GETUSERRESPONSE::::::::: $res");
      // Check if parsing was successful
      if (!res.success!) {
        debugPrint("Cannot store user: Parsing failed or success is false");
        return;
      }
      // Check if res.data is null
      if (res.data == null) {
        debugPrint("Cannot store user: User data is null");
        return;
      }

      // Store user data
      storageService.storeItem(
        key: currentUser,
        value: jsonEncode(res.data!.toJson()),
      );

      // Read and log stored user data
      String user = await storageService.readItem(key: currentUser);
      // debugPrint("saved user:::$user");

      // Update local user data
      userService.getLocalUser(user: res.data);
    } catch (e) {
      debugPrint("error storing user:::::::::::::::: $e");
    }
  }

  Future<ResModel> getUserDetails() async {
    try {
      debugPrint("📱 Fetching user details...");

      // ✅ Add timeout to prevent hanging
      final userId = await authenticationRepository
              .getUserId()
              .timeout(const Duration(seconds: 5)) ??
          "";

      if (userId.isEmpty) {
        debugPrint("⚠️ No user ID found - returning error");
        return ResModel(
          success: false,
          message: "User not authenticated",
          statusCode: 401,
        );
      }

      debugPrint('📱 USER ID: $userId');

      // ✅ Add timeout to API call
      final response = await connect()
          .get(ApiRoutes.getUser(userId))
          .timeout(const Duration(seconds: 15));

      debugPrint("📱 User Details API Response: ${response.statusCode}");

      // Check if the response is successful
      if (response.statusCode == 200 || response.statusCode == 201) {
        await storeUser(response);
      }

      // Parse response correctly into ResModel
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      debugPrint("❌ DioError in getUserDetails: ${e.message}");
      final parser = ResModelParser(e.response?.data ?? getErrorFromDio(e));
      return await parser.parseInBackground();
    } catch (e) {
      debugPrint("❌ Error in getUserDetails: $e");
      return ResModel(
        success: false,
        message: "Failed to fetch user details",
        statusCode: 400,
      );
    }
  }

  Future<ResModel> updateUser({required Map<String, dynamic>? user}) async {
    String? userId = await storageService.readItem(key: userID);

    try {
      // debugPrint('Making API call with data: $user');

      Response response =
          await connect().patch(ApiRoutes.updateUser(userId), data: user);

      // debugPrint('Response status code: ${response.statusCode}');
      // debugPrint('Response data type: ${response.data.runtimeType}');
      // debugPrint('api res:::::::::::: ${response.data}');

      // Parse response using the fixed parser
      final parser = ResModelParser(response.data);
      final result = await parser.parseInBackground();

      // debugPrint('Parsed result: $result');
      // debugPrint('Result success: ${result.success}');
      // debugPrint('Result message: ${result.message}');

      return result;
    } on DioError catch (e) {
      // debugPrint('DioError in updateUser: ${e.message}');
      // debugPrint('DioError response: ${e.response?.data}');

      // Handle DioError response
      if (e.response?.data != null) {
        try {
          final parser = ResModelParser(e.response!.data);
          return await parser.parseInBackground();
        } catch (parseError) {
          debugPrint('Error parsing DioError response: $parseError');
          return ResModel(
            success: false,
            message: e.message ?? "Network error",
            statusCode: e.response?.statusCode ?? 500,
          );
        }
      } else {
        return ResModel(
          success: false,
          message: getErrorFromDio(e),
          statusCode: e.response?.statusCode ?? 500,
        );
      }
    } catch (e) {
      // debugPrint('General error in updateUser: $e');
      // debugPrint('Error type: ${e.runtimeType}');

      return ResModel(
        success: false,
        message: e.toString(),
        statusCode: 400,
      );
    }
  }

  Future addPasswordAfterSignUp({required String? password}) async {
    String? userId = await storageService.readItem(key: userID);
    try {
      Response response = await connect().post(ApiRoutes.addPasswordAfterLogin,
          data: {"userid": userId, "newPassword": password});
      // debugPrint(response.data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      final parser = ResModelParser(e.response?.data ?? getErrorFromDio(e));
      return await parser.parseInBackground();
    } catch (e) {
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future getMXEUserNameSuggestions({required String? name}) async {
    try {
      Response response = await connect().get(ApiRoutes.generateRandomMxeTags,
          queryParameters: {"count": 7, "firstname": name});
      debugPrint(response.data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future addMxeTag({required String? tag}) async {
    String? userId = await storageService.readItem(key: userID);
    try {
      Response response = await connect().post(ApiRoutes.addMxeTag,
          data: {"userId": userId, "providedMXETag": tag});
      debugPrint(response.data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future getNotifications(
      {bool? isRead,
      bool? status,
      String? transactionType,
      num pageSize = 20,
      num pageNumber = 1}) async {
    String? userId = await storageService.readItem(key: userID);
    Map<String, dynamic> queryParams = {
      if (isRead != null) "isRead": isRead,
      if (status != null) "status": status,
      if (transactionType != null) "TransactionType": transactionType,
      "userId": userId,
      "pageSize": pageSize,
      "pageNumber": pageNumber
    };

    try {
      Response response = await connect()
          .get(ApiRoutes.getNotifications, queryParameters: queryParams);
      debugPrint(response.data);
      return notificationModelFromJson(response.data);
    } on DioError catch (e) {
      return notificationModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return NotificationResponse(
        message: e.toString(),
      );
    }
  }

  Future<ResModel> respondToFundRequest({
    required String requestId,
    required String response, // "accept" or "decline"
  }) async {
    debugPrint("📤 API REQUEST: respondToFundRequest");
    debugPrint("📤 Request ID: $requestId");
    debugPrint("📤 Response: $response");
    debugPrint("📤 Endpoint: ${ApiRoutes.postFundRequest}");

    try {
      // Get userId - you might need to import AuthenticationRepository
      String? userId = await getIt<AuthenticationRepository>().getUserId();

      // Convert response to required status format
      String status =
          response.toLowerCase() == 'accept' ? 'ACCEPTED' : 'DECLINED';

      Map<String, dynamic> requestData = {
        "userId": userId,
        "requestFundId": requestId, // Note: requestFundId, not requestId
        "transactionPin": userService.transactionPin, // You'll need to get this
        "status": status, // ACCEPTED or DECLINED
      };

      debugPrint("📤 Request body: $requestData");

      Response apiResponse = await connect().post(
        ApiRoutes.postFundRequest,
        data: requestData,
      );

      debugPrint("📥 API Response received:");
      debugPrint("📥 Status Code: ${apiResponse.statusCode}");
      debugPrint("📥 Response Data: ${apiResponse.data}");

      final parser = ResModelParser(apiResponse.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      debugPrint("❌ DioError: ${e.message}");
      debugPrint("❌ Response: ${e.response?.data}");
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      debugPrint("💥 Exception: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  // Future<ResModel> respondToFundRequest({
  //   required String requestId,
  //   required String response,
  // }) async {
  //   debugPrint("📤 API REQUEST: respondToFundRequest");
  //   debugPrint("📤 Request ID: $requestId");
  //   debugPrint("📤 Response: $response");
  //   debugPrint("📤 Endpoint: ${ApiRoutes.postFundRequest}");

  //   try {
  //     Map<String, dynamic> requestData = {
  //       "requestId": requestId,
  //       "response": response,
  //     };

  //     debugPrint("📤 Request body: $requestData");

  //     Response apiResponse = await connect().post(
  //       ApiRoutes.postFundRequest,
  //       data: requestData,
  //     );

  //     debugPrint("📥 API Response received:");
  //     debugPrint("📥 Status Code: ${apiResponse.statusCode}");
  //     debugPrint("📥 Response Data: ${apiResponse.data}");

  //     final parser = ResModelParser(apiResponse.data);
  //     return await parser.parseInBackground();
  //   } on DioError catch (e) {
  //     debugPrint("❌ DioError: ${e.message}");
  //     debugPrint("❌ Response: ${e.response?.data}");
  //     return resModelFromJson(
  //       e.response?.data ?? getErrorFromDio(e),
  //     );
  //   } catch (e) {
  //     debugPrint("💥 Exception: $e");
  //     return ResModel(message: e.toString(), statusCode: 400);
  //   }
  // }

  // Future<ResModel> respondToFundRequest({
  //   required String requestId,
  //   required String response, // "accept" or "decline"
  // }) async {
  //   try {
  //     Map<String, dynamic> requestData = {
  //       "requestId": requestId,
  //       "response": response, // "accept" or "decline"
  //     };

  //     Response apiResponse = await connect().post(
  //       ApiRoutes.postFundRequest, // "/requestsfund/respond"
  //       data: requestData,
  //     );

  //     debugPrint("Fund request response API: ${apiResponse.data}");
  //     final parser = ResModelParser(apiResponse.data);
  //     return await parser.parseInBackground();
  //   } on DioError catch (e) {
  //     return resModelFromJson(
  //       e.response?.data ?? getErrorFromDio(e),
  //     );
  //   } catch (e) {
  //     return ResModel(message: e.toString(), statusCode: 400);
  //   }
  // }

  Future getNotificationById({required String? id}) async {
    try {
      Response response =
          await connect().post(ApiRoutes.getNotificationById(id ?? ""));
      debugPrint('response from notificationById::::::::::: ${response.data}');
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future changePin({required String? pin, required String? otp}) async {
    try {
      Response response = await connect().post(ApiRoutes.changePin,
          data: {"uniqueVerificationCode": otp, "newPassword": pin});
      debugPrint(response.data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  // Future deleteUserAccount({
  //   required String? phoneNumber,

  // }) async {
  //   try {
  //     Response response = await connect().post(ApiRoutes.deleteUser,
  //         data: {"phoneNumber": phoneNumber});
  //     debugPrint(response.data);
  //     final parser = ResModelParser(response.data);
  //     return await parser.parseInBackground();
  //     // return resModelFromJson(response.data);
  //   } on DioError catch (e) {
  //     return resModelFromJson(
  //       e.response?.data ?? getErrorFromDio(e),
  //     );
  //   } catch (e) {
  //     return ResModel(message: e.toString(), statusCode: 400);
  //   }
  // }
}
