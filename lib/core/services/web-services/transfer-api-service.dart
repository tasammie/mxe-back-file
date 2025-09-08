import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:mxe_mobile/constant/api-routes.dart';
import 'package:mxe_mobile/core/model/request/mxe-tag-withdrawals.dart';
import 'package:mxe_mobile/core/model/request/transfer-request.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/core/services/user.service.dart';
import 'package:mxe_mobile/core/services/web-services/base-api.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/utils/network_exception.dart';
import 'package:mxe_mobile/utils/result-model-isolate.dart';

class TransferApiService {
  final AuthenticationRepository authenticationRepository;
  TransferApiService({required this.authenticationRepository});
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  StorageService storageService = getIt<StorageService>();
  UserService userService = getIt<UserService>();
  AppCache cache = getIt<AppCache>();

  Future<ResModel> getWithdrawalFee({
    required num amount,
    required String bankCode, // ✅ Added bankCode parameter
  }) async {
    try {
      debugPrint(
          '💰 Getting withdrawal fee for amount: $amount, bankCode: $bankCode');

      String? authToken = await authenticationRepository.getUserToken();

      final response = await connect().get(
        // ✅ Changed to POST
        ApiRoutes.withdrawalFee, // "/withdrawal/get-withdrawal-fee"
        queryParameters: {
          "amount": amount,
          "bankCode": bankCode, // ✅ Include bankCode in request
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $authToken",
            "Content-Type": "application/json",
            "Accept": "application/json",
          },
        ),
      );

      debugPrint("✅ Fee API response: ${response.data}");
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      debugPrint("❌ Error getting withdrawal fee: ${e.response?.data}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("❌ Exception getting withdrawal fee: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  // Future withdrawMoneyWithMxeTag(
  //     {required MxeTagWithdrawalRequest? request}) async {
  //   try {
  //     Response response = await connect()
  //         .post(ApiRoutes.withdrawWithMxeTag, data: request?.toJson());
  //     debugPrint(response.data);
  //     final parser = ResModelParser(response.data);
  //     return await parser.parseInBackground();
  //   } on DioError catch (e) {
  //     // Handle 403 token expiration specifically
  //     if (e.response?.statusCode == 403) {
  //       debugPrint('Token expired - 403 error');
  //       // Use the same parsing method as other errors
  //       return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
  //     }

  //     return resModelFromJson(
  //       e.response?.data ?? getErrorFromDio(e),
  //     );
  //   } catch (e) {
  //     return ResModel(message: e.toString(), statusCode: 400);
  //   }
  // }
  Future withdrawMoneyWithMxeTag(
      {required MxeTagWithdrawalRequest? request}) async {
    try {
      Response response = await connect()
          .post(ApiRoutes.withdrawWithMxeTag, data: request?.toJson());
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

  Future withdrawMoneyRequest({required SendMoneyRequest? request}) async {
    // print('hiiiiiiiii::: $request');
    print('📤 Sending Withdraw Money Request...');
    print('🔎 Payload: ${request?.toJson()}');
    try {
      String? authToken =
          await getIt<AuthenticationRepository>().getUserToken();

      Response response = await connect().post(
        ApiRoutes.withdrawal,
        data: request?.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $authToken",
            "Content-Type": "application/json",
          },
        ),
      );

      debugPrint('✅ API Response: ${response.data}');
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future resolveAccount(
      {required String? accountNo, required String? bankCode}) async {
    try {
      String? authToken =
          await getIt<AuthenticationRepository>().getUserToken();

      // Add logging to see what's being sent
      print(
          "ℹ️ Sending request with accountNo: $accountNo, bankCode: $bankCode");

      Response response = await connect().post(
        ApiRoutes.resolveAccount,
        data: {
          "userAccountNumber": accountNo,
          "userBankCode": bankCode,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $authToken",
            "Accept": "application/json",
            "Content-Type": "application/json",
          },
          sendTimeout: const Duration(milliseconds: 30000),
          receiveTimeout: const Duration(milliseconds: 30000),
        ),
      );

      // Add detailed logging of the response
      print("✅ Response received: ${response.statusCode}");
      print("✅ Response body: ${response.data}");

      return ResModelParser(response.data).parseInBackground();
    } on DioError catch (e) {
      print("❌ API Error Status: ${e.response?.statusCode}");
      print("❌ API Error Body: ${e.response?.data}");

      // Try to provide more context about the error
      if (e.response?.statusCode == 404) {
        print("⚠️ Account verification failed - account not found");
      }

      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      print("❌ Unexpected Error: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future getBanks() async {
    try {
      Response response = await connect().get(ApiRoutes.getBanks);
      debugPrint(response.data);
      final parser = BankResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return BankResModel(message: e.toString(), statusCode: 400);
    }
  }
}
