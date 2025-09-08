import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:mxe_mobile/constant/api-routes.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/enum/eSchedule.dart';
import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
import 'package:mxe_mobile/core/enum/status-enum.dart';
import 'package:mxe_mobile/core/model/card-response.dart';
import 'package:mxe_mobile/core/model/inflow-model.dart';
import 'package:mxe_mobile/core/model/insights-model.dart';
import 'package:mxe_mobile/core/model/request/card-request.dart';
import 'package:mxe_mobile/core/model/request/request-funds-model.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/model/user-response.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/ui/profile/statement/statement.vm.dart';
import 'package:mxe_mobile/utils/network_exception.dart';
import 'package:mxe_mobile/utils/result-model-isolate.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';

import '../storage-service.dart';
import '../user.service.dart';
import 'base-api.dart';

class TransactionsApiService {
  final AuthenticationRepository authenticationRepository;
  TransactionsApiService({required this.authenticationRepository});
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  StorageService storageService = getIt<StorageService>();
  UserService userService = getIt<UserService>();
  AppCache cache = getIt<AppCache>();

  storeUser(response) async {
    try {
      GetUserResponse res = userResModelFromJson(response.data);
      if (!res.success!) return;
      storageService.storeItem(
          key: currentUser, value: jsonEncode(res.data?.toJson()));
      userService.getLocalUser(user: res.data);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<ResModel> getUser() async {
    try {
      debugPrint("📱 Fetching user details...");

      // ✅ Add timeout to prevent hanging
      String userId = await authenticationRepository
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
      Response response = await connect()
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
      debugPrint("❌ DioError in getUser: ${e.message}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("❌ Error in getUser: $e");
      return ResModel(
        success: false,
        message: "Failed to fetch user details",
        statusCode: 400,
      );
    }
  }

  Future updateUser({required Map? user}) async {
    String? userId = await storageService.readItem(key: userID);
    try {
      Response response =
          await connect().patch(ApiRoutes.updateUser(userId), data: user);
      // debugPrint(response.data);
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

  Future addPasswordAfterSignUp({required String? password}) async {
    String? userId = await storageService.readItem(key: userID);
    try {
      Response response = await connect().post(ApiRoutes.addPasswordAfterLogin,
          data: {"userid": userId, "newPassword": password});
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
      num pageSize = 20,
      num pageNumber = 1}) async {
    String? userId = await storageService.readItem(key: userID);

    Map<String, dynamic> queryParams = {
      "isRead": isRead,
      "status": status,
      "userId": userId,
      "pageSize": pageSize,
      "pageNumber": pageNumber
    };

    try {
      Response response = await connect()
          .get(ApiRoutes.getNotifications, queryParameters: queryParams);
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

  Future getInflowAndOutflow(
      {TransferCurrency currency = TransferCurrency.ngn,
      InsightsTimeLineEnum timeLine = InsightsTimeLineEnum.allTime}) async {
    String? userId = await storageService.readItem(key: userID);

    Map<String, dynamic> queryParams = {
      "timeframe": timeLine.api,
      "Currency": currency.code,
      "userId": userId,
    };

    try {
      Response response = await connect()
          .get(ApiRoutes.getInflowAndOutFlow, queryParameters: queryParams);
      debugPrint(response.data);
      getIt<AppCache>().inflowAndOutflow.value =
          InflowAndOutflowModel.fromJson(resModelFromJson(response.data).data);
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

  Future getUserStatisticsInsights(
      {TransferCurrency currency = TransferCurrency.ngn,
      InsightsTimeLineEnum timeLine = InsightsTimeLineEnum.allTime}) async {
    String? userId = await storageService.readItem(key: userID);

    Map<String, dynamic> queryParams = {
      "timeframe": timeLine.api,
      "Currency": currency.code,
      "userId": userId,
    };

    try {
      Response response = await connect().get(
          ApiRoutes.getUserStatisticsAndInsights,
          queryParameters: queryParams);
      appCache.insightModel.value =
          InsightAndStatsModel.fromJson(resModelFromJson(response.data).data);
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

  Future getStatementOfAccount(
      {ASTimelineEnum timeLine = ASTimelineEnum.allTime}) async {
    String? userId = await storageService.readItem(key: userID);

    Map<String, dynamic> queryParams = {
      "Timeline": timeLine.title?.lowerCaseAndTrimSpaces
    };

    try {
      Response response = await connect().get(
          ApiRoutes.getUserTransactions(userId ?? ""),
          queryParameters: queryParams);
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

  Future getTransactionReceipt({required String id}) async {
    try {
      Response response =
          await connect().get(ApiRoutes.getTransactionReceipt(id));
      // debugPrint(response.data);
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

  Future<ResModel> getTransactionHistory() async {
    try {
      String userId = await authenticationRepository.getUserId() ?? "";
      Response response =
          await connect().get(ApiRoutes.transactionHistory(userId));

      // debugPrint("Transaction History Response: ${response.data}");

      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      debugPrint("DioError in getTransactionHistory: ${e.message}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("Error in getTransactionHistory: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future getTransactionSoa(
      {InsightsTimeLineEnum timeLine = InsightsTimeLineEnum.allTime}) async {
    Map<String, dynamic> queryParams = {"Timeline": timeLine.api};
    try {
      Response response = await connect().get(
          ApiRoutes.getTransactionSoa(
              await authenticationRepository.getUserId() ?? ""),
          queryParameters: queryParams);
      // debugPrint(response.data);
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

  Future<List<String>> searchUserName({required String? name}) async {
    try {
      Map<String, dynamic> queryParams = {
        "searchTerm": name,
      };
      Response response = await connect()
          .get(ApiRoutes.searchUserName, queryParameters: queryParams);

      debugPrint(response.data);

      // Parse the JSON string first
      Map<String, dynamic> json;
      if (response.data is String) {
        json = jsonDecode(response.data); // ← Add this line
      } else {
        json = response.data;
      }

      if (json['success'] == true && json['data'] is List) {
        return List<String>.from(json['data']);
      }
      return [];
    } on DioError catch (e) {
      debugPrint("Search error: $e");
      return [];
    } catch (e) {
      debugPrint("Search error: $e");
      return [];
    }
  }

  Future requestFunds({required RequestFunds? request}) async {
    try {
      Response response =
          await connect().post(ApiRoutes.requestFunds, data: request?.toMap());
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

  Future requestFundsHistory() async {
    try {
      Response response = await connect().get(ApiRoutes.requestFundById(
          await authenticationRepository.getUserId() ?? ""));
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

  Future createCard({CreateCardReq? request}) async {
    try {
      // String userId = await authenticationRepository.getUserId()?? "";
      String userId = await getIt<AuthenticationRepository>().getUserId() ?? "";
      // debugPrint("This is the User ID: $userId");
      // debugPrint("Request::::::::::: ${request?.toJson()}");
      Response response = await connect()
          .post(ApiRoutes.createCard(userId), data: request?.toJson());
      // debugPrint('API RESPONSE:::::::..... ${response.data}');
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      debugPrint("DioError Catch:::::::: ${e.response?.data ?? e.message}");
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      print('error.....................: $e');
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future<ResModel> getCardDetails(
      String cardId, bool includeTransactions) async {
    try {
      Response response = await connect().get(
        ApiRoutes.getCardDetails(cardId, includeTransactions),
      );

      // debugPrint("Raw Response: ${response.data}");

      final parser = ResModelParser(response.data);
      ResModel res = await parser.parseInBackground();

      if (res.message == "Request Successful" && res.data != null) {
        // debugPrint("Card details successfully retrieved.");
        return res;
      } else {
        // debugPrint("API Error: ${res.message}");
        return ResModel(
            message: res.message ?? "Failed to retrieve card details.",
            statusCode: response.statusCode ?? 400);
      }
    } on DioError catch (e) {
      debugPrint("DioError: ${e.message}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("Unexpected Error: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future<ResModel> topUpCard({
    required String cardId,
    required String pin,
    required num amount,
    required String walletCurrency,
  }) async {
    try {
      Response response = await connect().patch(
        ApiRoutes.topUpCard, // ✅ Ensure this is the correct API route
        data: {
          "cardId": cardId,
          "pin": pin,
          "amount": amount,
          "walletCurrency": walletCurrency
        },
      );

      final parser = ResModelParser(response.data);
      ResModel res = await parser.parseInBackground();
      // print('top up card from transaction: $res');
      return res;
    } on DioError catch (e) {
      debugPrint("DioError in topUpCard: ${e.message}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("Unexpected Error in topUpCard: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future<ResModel> withdrawFromCard({
    required String cardId,
    required String pin,
    required num amount,
    required String reason,
  }) async {
    try {
      Response response = await connect().patch(
        ApiRoutes.withdrawFromCard,
        data: {
          "cardId": cardId,
          "pin": pin,
          "amount": amount,
          "reason": reason,
        },
      );

      // print("✅ API Response: ${response.data}");
      return ResModelParser(response.data).parseInBackground();
    } on DioError catch (e) {
      final raw = e.response?.data;

      // 🛑 Check if HTML error instead of JSON
      if (raw is String && raw.contains("<!DOCTYPE html>")) {
        print("❌ HTML error received. Likely Heroku crashed.");
        return ResModel(
          message: "Server error: application temporarily unavailable.",
          statusCode: e.response?.statusCode ?? 503,
        );
      }

      // ✅ Fallback: try to parse valid JSON or default message
      try {
        return resModelFromJson(raw ?? getErrorFromDio(e));
      } catch (parseError) {
        print("❌ JSON parsing failed: $parseError");
        return ResModel(
          message: "Unexpected response from server",
          statusCode: e.response?.statusCode ?? 500,
        );
      }
    } catch (e) {
      print("❌ Unexpected Error: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future<List<Map<String, dynamic>>> getCardTransactionsSimple(
      {required String cardId}) async {
    try {
      Response response = await connect().get(
        ApiRoutes.cardTranscationHistory,
        queryParameters: {"cardId": cardId},
      );

      // debugPrint("🔍 Raw response type: ${response.data.runtimeType}");
      // debugPrint("🔍 Raw response: ${response.data}");

      // Handle the response more carefully
      dynamic rawData = response.data;

      // If it's a string, parse it as JSON
      if (rawData is String) {
        try {
          rawData = jsonDecode(rawData);
        } catch (e) {
          debugPrint("❌ JSON decode error: $e");
          return [];
        }
      }

      // debugPrint("🔍 Parsed data type: ${rawData.runtimeType}");

      // Check if we have the expected structure
      if (rawData is Map &&
          rawData['isSuccessful'] == true &&
          rawData['transactions'] != null) {
        // debugPrint("🔍 Found transactions field");

        // Get transactions safely
        dynamic transactionsData = rawData['transactions'];
        // debugPrint(
        //     "🔍 Transactions data type: ${transactionsData.runtimeType}");

        if (transactionsData is List) {
          List<Map<String, dynamic>> result = [];

          // Process each transaction manually to avoid type errors
          for (int i = 0; i < transactionsData.length; i++) {
            try {
              dynamic item = transactionsData[i];
              // debugPrint("🔍 Processing item $i: ${item.runtimeType}");

              if (item is Map) {
                // Convert to Map<String, dynamic> safely
                Map<String, dynamic> transaction = {};

                // Manually copy each field to ensure type safety
                transaction['id'] = item['id'];
                transaction['cardId'] = item['cardId']?.toString();
                transaction['merchantName'] =
                    item['merchantName']?.toString() ?? 'Unknown';
                transaction['transactionAmount'] = item['transactionAmount'];
                transaction['transactionTime'] =
                    item['transactionTime']?.toString() ?? '';
                transaction['transactionType'] =
                    item['transactionType']?.toString() ?? '';
                transaction['transactionStatus'] =
                    item['transactionStatus']?.toString() ?? '';
                transaction['currencyCode'] =
                    item['currencyCode']?.toString() ?? '';
                transaction['description'] =
                    item['description']?.toString() ?? '';

                result.add(transaction);
                debugPrint("✅ Added transaction ${i + 1}");
              }
            } catch (e) {
              debugPrint("❌ Error processing transaction $i: $e");
              continue; // Skip this transaction and continue with others
            }
          }

          debugPrint("✅ Successfully processed ${result.length} transactions");
          return result;
        }
      }

      debugPrint("⚠️ No valid transactions found");
      return [];
    } catch (e, stackTrace) {
      debugPrint("❌ Simple API Error: $e");
      debugPrint("❌ Stack trace: $stackTrace");
      return [];
    }
  }

  Future<ResModel> toggleCardStatus(
      {String? cardId, required bool activate}) async {
    try {
      debugPrint(
          "📤 Sending ${activate ? 'activate' : 'freeze'} card request to ${ApiRoutes.freezeCard}");

      final requestData = {"cardId": cardId, "activated": activate};

      final response = await connect().patch(
        ApiRoutes.freezeCard,
        data: requestData,
      );

      debugPrint("📥 Card status response: ${response.data}");
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      final errorMessage = getErrorFromDio(e);
      debugPrint("❌ Dio error updating card status: $errorMessage");
      return resModelFromJson(e.response?.data ?? errorMessage);
    } catch (e, s) {
      debugPrint("❌ Unknown error updating card status: $e\n$s");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future<ResModel> deleteCard({required String cardId}) async {
    try {
      debugPrint("📤 Sending delete card request for cardId: $cardId");

      Response response = await connect().delete(
        ApiRoutes.terminateCard(cardId),
      );

      debugPrint("📥 Delete card response: ${response.data}");
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      debugPrint("❌ DioError deleting card: ${e.message}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("❌ Unexpected error deleting card: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future<ResModel> createSchedulePayment({
    required Map<String, dynamic> scheduleData,
  }) async {
    try {
      debugPrint("🔄 Creating scheduled payment...");
      debugPrint("📤 Schedule data: $scheduleData");

      Response response = await connect().post(
        ApiRoutes.schedulePayment,
        data: scheduleData,
      );

      debugPrint("✅ Schedule Payment Response: ${response.data}");

      final parser = ResModelParser(response.data);
      ResModel result = await parser.parseInBackground();

      if (result.success == true) {
        debugPrint("🎉 Scheduled payment created successfully!");
      } else {
        debugPrint("❌ Failed to create scheduled payment: ${result.message}");
      }

      return result;
    } on DioError catch (e) {
      debugPrint("❌ DioError in createSchedulePayment: ${e.response?.data}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("❌ Error in createSchedulePayment: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  /// Get details of a specific scheduled payment by ID
  Future<ResModel> getScheduleDetailsById(String scheduleId) async {
    try {
      debugPrint("🔄 Fetching schedule details for ID: $scheduleId");

      Response response = await connect().get(
        ApiRoutes.getIndividualSchedulePaymentById(scheduleId),
      );

      debugPrint("✅ Schedule Details Response: ${response.data}");

      final parser = ResModelParser(response.data);
      ResModel result = await parser.parseInBackground();

      if (result.success == true) {
        debugPrint("📋 Successfully retrieved schedule details");
      } else {
        debugPrint("❌ Failed to get schedule details: ${result.message}");
      }

      return result;
    } on DioError catch (e) {
      debugPrint("❌ DioError in getScheduleDetailsById: ${e.response?.data}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("❌ Error in getScheduleDetailsById: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  /// Stop/cancel a scheduled payment
  Future<ResModel> stopScheduledPayment(String scheduleId,
      {String? reason}) async {
    try {
      debugPrint("🔄 Stopping scheduled payment: $scheduleId");

      Map<String, dynamic> requestData = {};
      if (reason != null && reason.isNotEmpty) {
        requestData['reason'] = reason;
      }

      Response response = await connect().delete(
        ApiRoutes.deleteSchedulePayment(scheduleId),
        data: requestData.isNotEmpty ? requestData : null,
      );

      debugPrint("✅ Stop Schedule Payment Response: ${response.data}");

      final parser = ResModelParser(response.data);
      ResModel result = await parser.parseInBackground();

      if (result.success == true) {
        debugPrint("🎉 Scheduled payment stopped successfully!");
      } else {
        debugPrint("❌ Failed to stop scheduled payment: ${result.message}");
      }

      return result;
    } on DioError catch (e) {
      debugPrint("❌ DioError in stopScheduledPayment: ${e.response?.data}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("❌ Error in stopScheduledPayment: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future<ResModel> getUserScheduledPayments(String userId) async {
    try {
      debugPrint("🔄 Fetching scheduled payments for user: $userId");

      Response response = await connect().get(
        ApiRoutes.getScheduledPayment(userId),
      );

      debugPrint("✅ User Scheduled Payments Response: ${response.data}");
      final parser = ResModelParser(response.data);
      ResModel result = await parser.parseInBackground();

      if (result.success == true) {
        debugPrint("📋 Successfully retrieved user scheduled payments");
      } else {
        debugPrint(
            "❌ Failed to get user scheduled payments: ${result.message}");
      }
      return result;
    } on DioError catch (e) {
      debugPrint("❌ DioError in getUserScheduledPayments: ${e.response?.data}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("❌ Error in getUserScheduledPayments: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  /// Update reminder settings for a scheduled payment
  Future<ResModel> updateReminderSettings(
      String scheduleId, bool enabled) async {
    try {
      debugPrint(
          "🔄 Updating reminder settings for schedule: $scheduleId -> $enabled");

      Map<String, dynamic> requestData = {
        'reminderOn': enabled,
      };

      Response response = await connect().patch(
        ApiRoutes.scheduleReminder(scheduleId),
        data: requestData,
      );

      debugPrint("✅ Update Reminder Response: ${response.data}");
      final parser = ResModelParser(response.data);
      ResModel result = await parser.parseInBackground();

      if (result.success == true) {
        debugPrint("🔔 Reminder settings updated successfully");
      } else {
        debugPrint("❌ Failed to update reminder settings: ${result.message}");
      }
      return result;
    } on DioError catch (e) {
      debugPrint("❌ DioError in updateReminderSettings: ${e.response?.data}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("❌ Error in updateReminderSettings: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }
}



//   Future<ResModel> payWithCard({
//   required num amount,
//   required String currency,
//   required String cardName,
//   required String cardNumber,
//   required String expiry,
//   required String cvv,
// }) async {
//   try {
//     Response response = await connect().post(
//       // ApiRoutes.payWithCard,
//       // data: {
//       //   "amount": amount,
//       //   "currency": currency,
//       //   "cardName": cardName,
//       //   "cardNumber": cardNumber,
//       //   "expiry": expiry,
//       //   "cvv": cvv,
//       // },
//     );
//     return resModelFromJson(response.data);
//   } on DioError catch (e) {
//     return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
//   } catch (e) {
//     return ResModel(message: e.toString(), statusCode: 400);
//   }
// }

  // Future freezeCard({required cardId}) async {
  //   try {
  //     Response response = await connect().patch(
  //         ApiRoutes.freezeCard(
  //             await authenticationRepository.getUserId() ?? ""),
  //         data: {
  //           "userId": await authenticationRepository.getUserId(),
  //           "freezeStatus": !(appCache.cardModel?.value.freezeStatus ?? false)
  //         });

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

