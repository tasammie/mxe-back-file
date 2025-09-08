import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mxe_mobile/constant/api-routes.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
import 'package:mxe_mobile/core/enum/status-enum.dart';
import 'package:mxe_mobile/core/model/inflow-model.dart';
import 'package:mxe_mobile/core/model/insights-model.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';
import 'package:mxe_mobile/core/model/request/request-funds-model.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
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

class BillsApiService {
  final AuthenticationRepository authenticationRepository;
  BillsApiService({required this.authenticationRepository});
  // final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  StorageService storageService = getIt<StorageService>();
  UserService userService = getIt<UserService>();
  AppCache cache = getIt<AppCache>();

  Future addMxeTag({required String? tag}) async {
    try {
      // ✅ Add timeout to prevent hanging
      String? userId = await storageService
          .readItem(key: userID)
          .timeout(const Duration(seconds: 5));

      if (userId == null || userId.isEmpty) {
        debugPrint("⚠️ No user ID found - returning error");
        return ResModel(
          success: false,
          message: "User not authenticated",
          statusCode: 401,
        );
      }

      Response response = await connect().post(ApiRoutes.addMxeTag, data: {
        "userId": userId,
        "providedMXETag": tag
      }).timeout(const Duration(seconds: 15));

      debugPrint("📱 Add MXE Tag response: ${response.statusCode}");

      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      debugPrint("❌ DioError in addMxeTag: ${e.message}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("❌ Error in addMxeTag: $e");
      return ResModel(
        success: false,
        message: "Failed to add MXE tag",
        statusCode: 400,
      );
    }
  }

  Future getNotifications(
      {bool? isRead,
      bool? status,
      num pageSize = 20,
      num pageNumber = 1}) async {
    try {
      // ✅ Add timeout to prevent hanging
      String? userId = await storageService
          .readItem(key: userID)
          .timeout(const Duration(seconds: 5));

      if (userId == null || userId.isEmpty) {
        debugPrint("⚠️ No user ID found - returning error");
        return ResModel(
          success: false,
          message: "User not authenticated",
          statusCode: 401,
        );
      }

      Map<String, dynamic> queryParams = {
        "isRead": isRead,
        "status": status,
        "userId": userId,
        "pageSize": pageSize,
        "pageNumber": pageNumber
      };

      Response response = await connect()
          .get(ApiRoutes.getNotifications, queryParameters: queryParams)
          .timeout(const Duration(seconds: 15));

      debugPrint("📱 Get notifications response: ${response.statusCode}");

      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      debugPrint("❌ DioError in getNotifications: ${e.message}");
      return resModelFromJson(e.response?.data ?? getErrorFromDio(e));
    } catch (e) {
      debugPrint("❌ Error in getNotifications: $e");
      return ResModel(
        success: false,
        message: "Failed to fetch notifications",
        statusCode: 400,
      );
    }
  }

  Future getInflowAndOutflow(
      {TransferCurrency currency = TransferCurrency.ngn,
      InsightsTimeLineEnum timeLine = InsightsTimeLineEnum.allTime}) async {
    try {
      // ✅ Add timeout to prevent hanging
      String? userId = await storageService
          .readItem(key: userID)
          .timeout(const Duration(seconds: 5));

      if (userId == null || userId.isEmpty) {
        debugPrint("⚠️ No user ID found - returning error");
        return ResModel(
          success: false,
          message: "User not authenticated",
          statusCode: 401,
        );
      }

      Map<String, dynamic> queryParams = {
        "timeframe": timeLine.api,
        "Currency": currency.code,
        "userId": userId,
      };

      Response response = await connect()
          .get(ApiRoutes.getInflowAndOutFlow, queryParameters: queryParams)
          .timeout(const Duration(seconds: 15));

      debugPrint("📱 Get inflow/outflow response: ${response.statusCode}");

      final parser = ResModelParser(response.data);
      final result = await parser.parseInBackground();

      if (result.isSuccess && result.data != null) {
        getIt<AppCache>().inflowAndOutflow.value =
            InflowAndOutflowModel.fromJson(result.data);
      }

      return result;
    } on DioError catch (e) {
      debugPrint("❌ DioError in getInflowAndOutflow: ${e.message}");
      final parser = ResModelParser(e.response?.data ?? getErrorFromDio(e));
      return await parser.parseInBackground();
    } catch (e) {
      debugPrint("❌ Error in getInflowAndOutflow: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future getUserStatisticsInsights(
      {TransferCurrency currency = TransferCurrency.ngn,
      InsightsTimeLineEnum timeLine = InsightsTimeLineEnum.allTime}) async {
    try {
      // ✅ Add timeout to prevent hanging
      String? userId = await storageService
          .readItem(key: userID)
          .timeout(const Duration(seconds: 5));

      if (userId == null || userId.isEmpty) {
        debugPrint("⚠️ No user ID found - returning error");
        return ResModel(
          success: false,
          message: "User not authenticated",
          statusCode: 401,
        );
      }

      Map<String, dynamic> queryParams = {
        "timeframe": timeLine.api,
        "Currency": currency.code,
        "userId": userId,
      };

      Response response = await connect()
          .get(ApiRoutes.getUserStatisticsAndInsights,
              queryParameters: queryParams)
          .timeout(const Duration(seconds: 15));

      debugPrint("📱 Get user statistics response: ${response.statusCode}");

      final parser = ResModelParser(response.data);
      final result = await parser.parseInBackground();

      if (result.isSuccess && result.data != null) {
        appCache.insightModel.value =
            InsightAndStatsModel.fromJson(result.data);
      }

      return result;
    } on DioError catch (e) {
      debugPrint("❌ DioError in getUserStatisticsInsights: ${e.message}");
      final parser = ResModelParser(e.response?.data ?? getErrorFromDio(e));
      return await parser.parseInBackground();
    } catch (e) {
      debugPrint("❌ Error in getUserStatisticsInsights: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future getStatementOfAccount(
      {ASTimelineEnum timeLine = ASTimelineEnum.allTime}) async {
    try {
      // ✅ Add timeout to prevent hanging
      String? userId = await storageService
          .readItem(key: userID)
          .timeout(const Duration(seconds: 5));

      if (userId == null || userId.isEmpty) {
        debugPrint("⚠️ No user ID found - returning error");
        return ResModel(
          success: false,
          message: "User not authenticated",
          statusCode: 401,
        );
      }

      Map<String, dynamic> queryParams = {
        "Timeline": timeLine.title?.lowerCaseAndTrimSpaces
      };

      Response response = await connect()
          .get(ApiRoutes.getUserTransactions(userId),
              queryParameters: queryParams)
          .timeout(const Duration(seconds: 15));

      debugPrint("📱 Get statement response: ${response.statusCode}");

      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      debugPrint("❌ DioError in getStatementOfAccount: ${e.message}");
      final parser = ResModelParser(e.response?.data ?? getErrorFromDio(e));
      return await parser.parseInBackground();
    } catch (e) {
      debugPrint("❌ Error in getStatementOfAccount: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future getTransactionReceipt({required String id}) async {
    try {
      Response response = await connect()
          .get(ApiRoutes.getTransactionReceipt(id))
          .timeout(const Duration(seconds: 15));

      debugPrint("📱 Get transaction receipt response: ${response.statusCode}");

      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      debugPrint("❌ DioError in getTransactionReceipt: ${e.message}");
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      debugPrint("❌ Error in getTransactionReceipt: $e");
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

  Future searchUserName({required String? name}) async {
    try {
      Map<String, dynamic> queryParams = {
        "searchTerm": name,
      };
      Response response = await connect()
          .get(ApiRoutes.searchUserName, queryParameters: queryParams);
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

  // Add these methods to your existing BillsApiService class

  Future<ResModel> getAllAirtimeProviders() async {
    try {
      Response response = await connect().get(ApiRoutes.getAllAirtimeProviders);
      debugPrint('get all network service ${response.data}');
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

  Future buyAirtime({required AirtimeRequest request}) async {
    try {
      Response response = await connect()
          .post(ApiRoutes.purchaseAirtime, data: request.toJson());
      debugPrint('response from the api ${response.data}');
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

  Future<ResModel> getDataPlans(String providerId) async {
    try {
      Response response =
          await connect().get(ApiRoutes.getDataPlans(providerId));
      debugPrint('get all data plan ${response}');
      debugPrint('get all data plan ${response.data}');
      debugPrint('get all data plan ${response.statusCode}');
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      debugPrint("Error fetching data plans: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future<ResModel> purchaseData(DataPurchaseRequest request) async {
    try {
      Response response =
          await connect().post(ApiRoutes.dataPurchase, data: request.toJson());
      debugPrint(response.data);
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

// Add this method to your existing BillsApiService class

// Add these methods to your existing BillsApiService class

  Future<ResModel> getAllCableProviders() async {
    try {
      Response response = await connect().get(ApiRoutes.getCableProviders);
      debugPrint('get all cable providers ${response.data}');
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

  Future<ResModel> getCablePlans(String merchantPublicId) async {
    try {
      Response response =
          await connect().get(ApiRoutes.getCablePlans(merchantPublicId));
      debugPrint('get cable plans for $merchantPublicId: ${response.data}');
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      debugPrint("Error fetching cable plans: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future<ResModel> purchaseCable(CablePurchaseRequest request) async {
    try {
      Response response =
          await connect().post(ApiRoutes.cablePurchase, data: request.toJson());
      debugPrint('cable purchase response: ${response.data}');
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

  // Add these methods to your existing BillsApiService class

  Future<ResModel> getAllElectricityProviders() async {
    try {
      Response response =
          await connect().get(ApiRoutes.getElectricityProviders);
      debugPrint('get all electricity providers ${response.data}');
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

  Future<ResModel> verifyElectricityMeter({
    required String meterNumber,
    required String providerId,
    required String amount,
    required String merchantPlan, // Added merchantPlan parameter
  }) async {
    try {
      Response response = await connect().post(
        ApiRoutes.verifyElectricityMeter,
        data: {
          'meterNumber': meterNumber,
          'providerId': providerId,
          'amount': amount,
          'merchantPlan': merchantPlan, // Added merchantPlan to request
        },
      );
      debugPrint('verify electricity meter response: ${response.data}');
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

// Future<ResModel> verifyElectricityMeter({
//   required String meterNumber,
//   required String providerId,
//   required String amount,

// }) async {
//   try {
//     Response response = await connect().post(
//       ApiRoutes.verifyElectricityMeter,
//       data: {
//         'meterNumber': meterNumber,
//         'providerId': providerId,
//         'amount': amount,
//       },
//     );
//     debugPrint('verify electricity meter response: ${response.data}');
//     final parser = ResModelParser(response.data);
//     return await parser.parseInBackground();
//   } on DioError catch (e) {
//     return resModelFromJson(
//       e.response?.data ?? getErrorFromDio(e),
//     );
//   } catch (e) {
//     return ResModel(message: e.toString(), statusCode: 400);
//   }
// }

  Future<ResModel> purchaseElectricity(
      ElectricityPurchaseRequest request) async {
    try {
      Response response = await connect().post(
        ApiRoutes.electricityPurchase,
        data: request.toJson(),
      );
      debugPrint('electricity purchase response: ${response.data}');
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
}
