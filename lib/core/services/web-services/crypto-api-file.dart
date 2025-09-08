import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/constant/api-routes.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/core/services/user.service.dart';
import 'package:mxe_mobile/core/services/web-services/base-api.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/utils/network_exception.dart';

class CryptoMarketApiService {
  final Dio _dio = connect();
  final StorageService storageService = getIt<StorageService>();
  final UserService userService = getIt<UserService>();
  static bool isLoading = false;

  //  Future fetchMarketPricesAndCoin(
  Future<List<Map<String, dynamic>>> fetchMarketPricesAndCoin(
      {int? limit}) async {
    try {
      // debugPrint("📡 Fetching market prices and coins...");
      final response = await _dio.get(ApiRoutes.getMarketPrice);

      if (response.statusCode == 200) {
        return _parseResponse(response.data);
      } else {
        throw NetworkExceptions.defaultError(
            "Failed to fetch market prices: ${response.statusCode}");
      }
    } on DioError catch (e) {
      return _handleDioError(e, () => fetchMarketPricesAndCoin(limit: limit));
    } catch (e) {
      throw NetworkExceptions.unexpectedError();
    }
  }

  /// **Fetch watchlist currencies**
  // Future<List<Map<String, dynamic>>> fetchWatchlistCurrencies() async {
  //   try {
  //     // debugPrint("📡 Fetching watchlist currencies...");
  //     final response = await _dio.get(ApiRoutes.getMarketPrice);

  //     if (response.statusCode == 200) {
  //       return _parseResponse(response.data);
  //     } else {
  //       throw NetworkExceptions.defaultError(
  //           "Failed to fetch watchlist: ${response.statusCode}");
  //     }
  //   } on DioError catch (e) {
  //     return _handleDioError(e, fetchWatchlistCurrencies);
  //   } catch (e) {
  //     throw NetworkExceptions.unexpectedError();
  //   }
  // }

  /// **Fetch top movers**
  Future<List<Map<String, dynamic>>> fetchTopMoversCurrencies() async {
    try {
      // debugPrint("📡 Fetching top movers...");
      final response = await _dio.get(ApiRoutes.topMovers);

      if (response.statusCode == 200) {
        return _parseResponse(response.data);
      } else {
        throw NetworkExceptions.defaultError(
            "Failed to fetch top movers: ${response.statusCode}");
      }
    } on DioError catch (e) {
      return _handleDioError(e, fetchTopMoversCurrencies);
    } catch (e) {
      throw NetworkExceptions.unexpectedError();
    }
  }

  Future<List<Map<String, dynamic>>> fetchUserTransactions(
      String userId) async {
    try {
      final response = await _dio.get(ApiRoutes.allTranscation(userId));

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data["transactions"]);
      } else {
        throw NetworkExceptions.defaultError("Failed to fetch transactions");
      }
    } catch (e) {
      debugPrint("⚠️ API Error: $e");
      throw NetworkExceptions.unexpectedError();
    }
  }

  /// **Fetch historical data**

  Future<List<Map<String, dynamic>>> fetchHistoricalData({
    required String market,
    required String period,
    DateTime? date,
    int limit = 30,
    String interval = "1d",
  }) async {
    try {
      final url = ApiRoutes.cryptoGraphs(market);
      // debugPrint("🔍 Fetching historical data for $market...");
      // debugPrint("📡 Full URL: $url");
      // debugPrint(
      //     "🔹 Query Parameters: period=$period, limit=$limit, interval=$interval, date=${date?.toUtc().toIso8601String()}");

      final queryParameters = {
        "period": period,
        "limit": limit,
        "interval": interval,
      };
      if (date != null) {
        queryParameters["date"] = date.toUtc().toIso8601String();
      }

      final response = await _dio.get(url, queryParameters: queryParameters);
      debugPrint("📨 ....++++++......Raw Response: ${response.data}");

      if (response.statusCode == 200) {
        dynamic rawData = response.data;
        late Map<String, dynamic> responseData;

        // ✅ Safely handle response as either JSON string or Map
        if (rawData is String) {
          responseData = jsonDecode(rawData);
        } else if (rawData is Map<String, dynamic>) {
          responseData = rawData;
        } else {
          throw NetworkExceptions.defaultError(
              "⚠️ Unexpected API response type.");
        }

        // ✅ Validate the response format
        if (responseData["status"] == "success" &&
            responseData["data"] != null) {
          final List<dynamic> dataList = responseData["data"];

          if (dataList.isNotEmpty) {
            return dataList.cast<Map<String, dynamic>>();
          } else {
            throw NetworkExceptions.defaultError(
                "⚠️ No historical data available.");
          }
        } else {
          throw NetworkExceptions.defaultError(
              "⚠️ Invalid response format from API.");
        }
      } else {
        throw NetworkExceptions.defaultError(
            "⚠️ Failed to fetch historical data. Status Code: ${response.statusCode}");
      }
    } on DioError catch (e) {
      debugPrint("❌ Dio Error: ${e.response?.data}");
      throw NetworkExceptions.getDioException(e);
    } catch (e) {
      debugPrint("⚠️ Unexpected Error: $e");
      throw NetworkExceptions.unexpectedError();
    }
  }

  /// **Fetch market stats**
  Future<Map<String, dynamic>> fetchMarketStats(String market) async {
    try {
      // Append "usdt" to the market symbol
      final String formattedMarket = market.toLowerCase().endsWith("usdt")
          ? market.toLowerCase()
          : "${market.toLowerCase()}usdt";

      // debugPrint("Fetching stats for $formattedMarket...");

      final response = await _dio.get(
        ApiRoutes.cryptoGraphs(
            formattedMarket), // Use the formatted market symbol
        options:
            Options(responseType: ResponseType.json), // Force JSON decoding
      );

      // Log the raw response
      // debugPrint("+++++++++Raw response: ${response.data}");
      // debugPrint("Response headers: ${response.headers}");
      // debugPrint("Response type: ${response.data.runtimeType}");

      if (response.statusCode == 200) {
        // Check if the response is a Map
        if (response.data is Map<String, dynamic>) {
          final Map<String, dynamic> responseData = response.data;

          // Check if the response contains the expected data
          if (responseData["status"] == "success" &&
              responseData["data"] != null) {
            final List<dynamic> dataList = responseData["data"];

            // Check if the data list is not empty
            if (dataList.isNotEmpty) {
              final Map<String, dynamic> data =
                  dataList[0]; // Use the first item in the list
              return {
                "volume_24h": data["volume"] ?? "N/A",
                "all_time_high": data["high"] ?? "N/A",
                "all_time_low": data["low"] ?? "N/A",
                "market_cap": data["open"] ?? "N/A",
                // "price_usd": data["price_usd"] ?? "N/A",
                // "change_24h": data["percent_change_24h"] ?? "N/A",
              };
            } else {
              // Return default values if the data list is empty
              // debugPrint("⚠️ No market stats available for $formattedMarket");
              return {
                "volume_24h": "N/A",
                "all_time_high": "N/A",
              };
            }
          } else {
            throw NetworkExceptions.defaultError("Invalid response format");
          }
        } else {
          throw NetworkExceptions.defaultError("Invalid response format");
        }
      } else {
        throw NetworkExceptions.defaultError("Failed to fetch market stats");
      }
    } catch (e) {
      debugPrint("⚠️ API Error: $e");
      throw NetworkExceptions.unexpectedError();
    }
  }

  /// **Parses API response**
  List<Map<String, dynamic>> _parseResponse(dynamic data) {
    try {
      if (data is String) data = jsonDecode(data);
      if (data is List) return data.cast<Map<String, dynamic>>();
      if (data is Map<String, dynamic> && data.containsKey("wallets")) {
        return (data["wallets"] as List).cast<Map<String, dynamic>>();
      }
      throw NetworkExceptions.unableToProcess();
    } catch (e) {
      throw NetworkExceptions.formatException();
    }
  }

  /// **Handles API rate limit errors & retries**
  Future<T> _handleDioError<T>(DioError e, Future<T> Function() retry) async {
    debugPrint("❌ DioError: ${e.response?.statusCode} - ${e.message}");
    if (e.response?.statusCode == 429) {
      debugPrint("⚠️ Rate limit exceeded. Retrying...");
      return retry();
    }
    throw NetworkExceptions.getDioException(e);
  }

  Future<ResModel> fetchUserWallets(String userId) async {
    try {
      String walletEndpoint = ApiRoutes.getUserWallet(userId);
      Response response = await connect().get(walletEndpoint);

      debugPrint(
          "Wallet API Status: ${response.statusCode}, Data Type: ${response.data.runtimeType}");

      dynamic responseData = response.data;
      if (responseData is String) {
        try {
          responseData = jsonDecode(responseData);
        } catch (e) {
          debugPrint("Error decoding JSON: $e");
          return ResModel(
              success: false,
              statusCode: response.statusCode,
              message: "Invalid response format");
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ResModel.fromJson({
          "success": true,
          "statusCode": response.statusCode,
          "data": responseData,
          ...(responseData is Map ? responseData : {})
        });
      } else {
        return ResModel(
            success: false,
            statusCode: response.statusCode,
            message: responseData is Map
                ? responseData["message"] ?? "Request failed"
                : "Request failed",
            data: responseData);
      }
    } catch (e) {
      debugPrint("Wallet API Error: $e");
      return ResModel(success: false, message: "Network error occurred");
    }
  }

  /// **Fetch ticker price**
  /// Fetches the ticker price for a given currency.
  /// Returns a map containing the ticker data.
  /// Throws an exception if the API call fails or if the response is invalid.
  /// Example usage:
  /// ```dart
  /// final tickerData = await cryptoApiService.getTicker("BTC");
  ///
  Future<Map<String, dynamic>> getTicker(String currency) async {
    try {
      final response = await _dio.get(ApiRoutes.getTicker(currency));
      // debugPrint("API Response: ${response.data}");
      // debugPrint("👉 Raw Response Type: ${response.data.runtimeType}");

      // ✅ Decode if response is a raw JSON string
      final responseData =
          response.data is String ? jsonDecode(response.data) : response.data;

      // debugPrint("✅ Decoded Response Data: $responseData");

      if (response.statusCode == 200) {
        if (responseData['status'] == 'success') {
          final data = responseData['data'];
          // debugPrint("Data Object: $data");

          if (data != null && data is Map<String, dynamic>) {
            return data;
          } else {
            throw Exception("Invalid data format received from API.");
          }
        } else {
          throw Exception("API Error: ${responseData['message']}");
        }
      } else {
        throw Exception(
            "Failed to fetch ticker: Status code ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("❌ Error fetching ticker price: $e");
      return {};
    }
  }

  Future<Map<String, dynamic>> swapCrypto(
      Map<String, dynamic> requestBody) async {
    try {
      debugPrint("🚀 Swap request: $requestBody");

      final response = await _dio.post(ApiRoutes.swapCrypto, data: requestBody);
      debugPrint("📡 Swap response: ${response.data}");

      final data = response.data;

      if (data is Map<String, dynamic>) {
        return data;
      }

      if (data is String) {
        final parsed = jsonDecode(data); // ← This needs the import
        if (parsed is Map<String, dynamic>) {
          return parsed;
        }
      }

      return {"success": false, "message": "Invalid response format"};
    } catch (e) {
      debugPrint("❌ Error swapping crypto: $e");

      if (e is DioError && e.response?.data != null) {
        final errorData = e.response!.data;

        if (errorData is Map<String, dynamic>) {
          return errorData;
        }

        if (errorData is String) {
          try {
            final parsed = jsonDecode(errorData); // ← This needs the import
            if (parsed is Map<String, dynamic>) {
              return parsed;
            }
          } catch (_) {
            return {"success": false, "message": errorData};
          }
        }

        return {"success": false, "message": errorData.toString()};
      }

      return {"success": false, "message": "Network error"};
    }
  }

  // Future<Map<String, dynamic>> swapCrypto(
  //     Map<String, dynamic> requestBody) async {
  //   try {
  //     debugPrint("🚀 Swap request: $requestBody");

  //     final response = await _dio.post(
  //       ApiRoutes.swapCrypto,
  //       data: requestBody,
  //     );

  //     debugPrint("📡 Swap response: ${response.data}");

  //     // ✅ Ensure we always return a Map
  //     if (response.data is Map<String, dynamic>) {
  //       return response.data;
  //     } else {
  //       return {"success": false, "message": "Invalid response format"};
  //     }
  //   } catch (e) {
  //     debugPrint("❌ Error swapping crypto: $e");

  //     // ✅ Handle DioError properly
  //     if (e is DioError && e.response?.data != null) {
  //       if (e.response!.data is Map<String, dynamic>) {
  //         return e.response!.data;
  //       } else {
  //         return {"success": false, "message": e.response!.data.toString()};
  //       }
  //     }

  //     // ✅ Always return a Map
  //     return {
  //       "success": false,
  //       "message": "Network error: Please check your connection"
  //     };
  //   }
  // }

  Future getUserDetails(String quidaxId) async {
    try {
      final response = await _dio.get(ApiRoutes.getUser(quidaxId));
      if (response.statusCode == 200) {
        return _parseResponse(response.data);
      } else {
        throw NetworkExceptions.defaultError("Failed to fetch user details");
      }
    } catch (e) {
      throw NetworkExceptions.unexpectedError();
    }
  }

  Future getCoinSymbolDetails(String symbol) async {
    try {
      final response = await _dio.get(ApiRoutes.coinSymbol(symbol));
      // debugPrint("🔗 API URL:::::::::: ${ApiRoutes.coinSymbol(symbol)}");
      // debugPrint("🔗 API Response:::::::::: ${response.data}");
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['data']; // Return coin details
      } else {
        throw Exception(
            "Failed to fetch coin symbol: ${response.data['message']}");
      }
    } catch (e) {
      debugPrint("❌ Error fetching coin symbol: $e");
      return {};
    }
  }

  Future<Map<String, dynamic>> fetchTransactionStatus(String userId) async {
    try {
      final response = await _dio.get(
        ApiRoutes.transactionStatus(userId),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(
            "Failed to fetch transaction status: ${response.data['message']}");
      }
    } catch (e) {
      debugPrint("❌ Error fetching transaction status: $e");
      return {"status": "unknown", "message": e.toString()};
    }
  }

  /// **Get user watchlist**
  // Future<List<Map<String, dynamic>>> getUserWatchlist() async {
  //   try {
  //     final response = await _dio.get(ApiRoutes.getWatchlist);

  //     if (response.statusCode == 200) {
  //       return _parseResponse(response.data);
  //     } else {
  //       throw NetworkExceptions.defaultError("Failed to fetch watchlist");
  //     }
  //   } on DioError catch (e) {
  //     return _handleDioError(e, getUserWatchlist);
  //   } catch (e) {
  //     debugPrint("❌ Watchlist fetch error: $e");
  //     return [];
  //   }
  // }
  /// **Get user watchlist**
  // /// **Get user watchlist**
  // Future<List<Map<String, dynamic>>> getUserWatchlist() async {
  //   try {
  //     final user = userService.userCredentials.value;
  //     final response = await _dio.get(
  //       ApiRoutes.getWatchlist,
  //       queryParameters: {"userId": user.id}, // Use queryParameters for GET
  //     );

  //     if (response.statusCode == 200) {
  //       return _parseResponse(response.data);
  //     } else {
  //       throw NetworkExceptions.defaultError("Failed to fetch watchlist");
  //     }
  //   } on DioError catch (e) {
  //     debugPrint("❌ Watchlist fetch error: ${e.response?.data}");
  //     return [];
  //   } catch (e) {
  //     debugPrint("❌ Watchlist fetch error: $e");
  //     return [];
  //   }
  // }

  /// **Add currency to watchlist**
  Future<void> addToWatchlist(String coinId) async {
    try {
      final user = userService.userCredentials.value;
      debugPrint("🔍 User ID: ${user.id}"); // Add this debug line
      debugPrint("🔍 User name: ${user.firstName}");
      final response = await _dio.post(
        ApiRoutes.addToWatchlist,
        data: {
          "userId": user.id,
          "coinId": coinId,
        },
      );
      debugPrint("📡 API Response: ${response.data}"); // Add this line
      // Handle both success and conflict (already exists) as success
      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 409) {
        return; // Success - either added or already exists
      } else {
        throw NetworkExceptions.defaultError("Failed to add to watchlist");
      }
    } on DioError catch (e) {
      // Handle 409 conflict (already exists) as success
      if (e.response?.statusCode == 409) {
        return; // Already in watchlist - treat as success
      }
      throw NetworkExceptions.getDioException(e);
    } catch (e) {
      debugPrint("❌ Add to watchlist error: $e");
      throw NetworkExceptions.unexpectedError();
    }
  }

  /// **Get user watchlist**
  // Future<List<Map<String, dynamic>>> getUserWatchlist() async {
  //   try {
  //     final user = userService.userCredentials.value;
  //     final response = await _dio.get(
  //       ApiRoutes.getWatchlist,
  //       queryParameters: {"userId": user.id},
  //     );

  //     if (response.statusCode == 200) {
  //       return _parseResponse(response.data);
  //     } else {
  //       throw NetworkExceptions.defaultError("Failed to fetch watchlist");
  //     }
  //   } on DioError catch (e) {
  //     debugPrint("❌ Watchlist fetch error: ${e.response?.data}");
  //     return [];
  //   } catch (e) {
  //     debugPrint("❌ Watchlist fetch error: $e");
  //     return [];
  //   }
  // }

  /// **Get user watchlist**
  // Future<List<Map<String, dynamic>>> getUserWatchlist() async {
  //   if (isLoading) return [];
  //   isLoading = true;
  //   try {
  //     final user = userService.userCredentials.value;

  //     // 🔍 DEBUG: Check token status before making request
  //     final token = await getIt<AuthenticationRepository>().getUserToken();
  //     debugPrint("🔍 WATCHLIST DEBUG:");
  //     debugPrint("🔍 User ID: ${user.id}");
  //     debugPrint("🔍 Token exists: ${token != null}");
  //     debugPrint("🔍 Token length: ${token?.length}");
  //     debugPrint("🔍 Making watchlist request...");

  //     final response = await _dio.get(
  //       ApiRoutes.getWatchlist,
  //       queryParameters: {"userId": user.id},
  //     );

  //     debugPrint("🔍 Watchlist response status: ${response.statusCode}");
  //     debugPrint("🔍 Watchlist response data: ${response.data}");

  //     if (response.statusCode == 200) {
  //       return _parseResponse(response.data);
  //     } else {
  //       throw NetworkExceptions.defaultError("Failed to fetch watchlist");
  //     }
  //   } on DioError catch (e) {
  //     debugPrint("❌ Watchlist DioError: ${e.response?.statusCode}");
  //     debugPrint("❌ Watchlist error data: ${e.response?.data}");
  //     debugPrint("❌ Watchlist error message: ${e.message}");
  //     return [];
  //   } catch (e) {
  //     debugPrint("❌ Watchlist general error: $e");
  //     return [];
  //   } finally {
  //     isLoading = false;
  //     debugPrint("🔍 Watchlist loading complete");
  //   }
  // }

  static bool _isLoading = false;
  static DateTime? _lastSuccessfulLoad;

  Future<List<Map<String, dynamic>>> getUserWatchlist() async {
    // Don't block if it's been more than 10 seconds since last attempt
    final now = DateTime.now();
    if (_isLoading &&
        _lastSuccessfulLoad != null &&
        now.difference(_lastSuccessfulLoad!).inSeconds < 10) {
      debugPrint("🚫 Watchlist already loading, skipping...");
      return [];
    }

    _isLoading = true;

    try {
      final user = userService.userCredentials.value;

      debugPrint("🔍 Making watchlist request...");
      final response = await _dio.get(
        ApiRoutes.getWatchlist,
        queryParameters: {"userId": user.id},
      );

      if (response.statusCode == 200) {
        _lastSuccessfulLoad = now;
        debugPrint("✅ Watchlist loaded successfully");
        return _parseResponse(response.data);
      } else {
        throw NetworkExceptions.defaultError("Failed to fetch watchlist");
      }
    } catch (e) {
      debugPrint("❌ Watchlist error: $e");
      return [];
    } finally {
      // Always reset the loading flag
      _isLoading = false;
    }
  }

  /// **Remove currency from watchlist**
  Future<void> removeFromWatchlist(String id) async {
    try {
      final user = userService.userCredentials.value;
      final response = await _dio.delete(
        ApiRoutes.removeFromWatchlist,
        data: {
          "userId": user.id,
          "coinId": id.toLowerCase(),
        },
      );

      if (response.statusCode == 200 ||
          response.statusCode == 204 ||
          response.statusCode == 404) {
        return;
      } else {
        throw NetworkExceptions.defaultError("Failed to remove from watchlist");
      }
    } on DioError catch (e) {
      if (e.response?.statusCode == 404) {
        return;
      }
      throw NetworkExceptions.getDioException(e);
    } catch (e) {
      debugPrint("❌ Remove from watchlist error: $e");
      throw NetworkExceptions.unexpectedError();
    }
  }

  // /// **Remove currency from watchlist**
  // Future<void> removeFromWatchlist(String symbol) async {
  //   try {
  //     final user = userService.userCredentials.value;
  //     final response = await _dio.delete(
  //       ApiRoutes.removeFromWatchlist,
  //       data: {
  //         "userId": user.id,
  //         "coinId": symbol.toLowerCase(),
  //       },
  //     );

  //     // Handle success and not found (already removed) as success
  //     if (response.statusCode == 200 ||
  //         response.statusCode == 204 ||
  //         response.statusCode == 404) {
  //       return; // Success - either removed or wasn't there
  //     } else {
  //       throw NetworkExceptions.defaultError("Failed to remove from watchlist");
  //     }
  //   } on DioError catch (e) {
  //     // Handle 404 not found (already removed) as success
  //     if (e.response?.statusCode == 404) {
  //       return; // Not in watchlist - treat as success
  //     }
  //     throw NetworkExceptions.getDioException(e);
  //   } catch (e) {
  //     debugPrint("❌ Remove from watchlist error: $e");
  //     throw NetworkExceptions.unexpectedError();
  //   }
  // }
}
