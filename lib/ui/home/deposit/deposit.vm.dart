import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/web-services/crypto-api-file.dart';
import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
import 'package:mxe_mobile/core/services/web-services/transfer-api-service.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/widgets/select-currency-bottomsheet.dart';

class DepositViewModel extends BaseViewModel {
  // Dependencies
  final _transferApi = getIt<TransferApiService>();
  final _authenticationRepo = getIt<AuthenticationRepository>();
  final _transactionApi = getIt<TransactionsApiService>();
  final _cryptoMarketApi = getIt<CryptoMarketApiService>();
  final _userApi = getIt<UserApiService>();

  // Basic funding properties
  ValueNotifier<Currency> currency = ValueNotifier(Currency.ngn);
  ValueNotifier<FundType> fundType = ValueNotifier(FundType.bankTransfer);
  num numAmount = 0;
  TextEditingController amountController = TextEditingController();

  // Crypto properties
  ValueNotifier<String> selectedCrypto = ValueNotifier("Bitcoin");
  ValueNotifier<String> selectedCryptoSymbol = ValueNotifier("BTC");
  ValueNotifier<String> cryptoImageUrl = ValueNotifier("");
  ValueNotifier<double> cryptoAmount = ValueNotifier(0.0);
  ValueNotifier<double> exchangeRate = ValueNotifier(0.0);
  ValueNotifier<bool> isLoadingRate = ValueNotifier(false);
  ValueNotifier<String> rateError = ValueNotifier("");

  // Transaction properties
  ValueNotifier<String> depositAddress = ValueNotifier("");
  ValueNotifier<String> transactionId = ValueNotifier("");
  ValueNotifier<String> transactionStatus = ValueNotifier("pending");

  // Getters
  bool get hasAmount => numAmount > 1;
  bool get canProceedToCrypto =>
      hasAmount && exchangeRate.value > 0 && !isLoadingRate.value;
  double get transactionFee => numAmount * 0.02;

  String get formattedCryptoAmount {
    return "${cryptoAmount.value.toStringAsFixed(8)} ${selectedCryptoSymbol.value}";
  }

  String get formattedExchangeRate {
    if (exchangeRate.value > 0) {
      return "1 ${selectedCryptoSymbol.value} = ₦${exchangeRate.value.toStringAsFixed(2)}";
    }
    return "Rate not available";
  }

  static bool isVerified(bool check) => check;

  /// Updates the deposit amount and recalculates crypto equivalent
  void setAmount(String amount) {
    numAmount = num.tryParse(amount) ?? 0;
    amountController.text =
        formatPrice(amount).substring(1).replaceAll(".00", "");

    if (exchangeRate.value > 0) {
      cryptoAmount.value = numAmount / exchangeRate.value;
    }
    notifyListeners();
  }

  /// Updates the selected currency
  void setCurrency(Currency newCurrency) {
    currency.value = newCurrency;
    notifyListeners();
  }

  /// Updates the funding type
  void setFundType(FundType newFundType) {
    fundType.value = newFundType;
    notifyListeners();
  }

  /// Sets the selected cryptocurrency and fetches its exchange rate
  Future<void> setSelectedCrypto({
    required String cryptoName,
    required String cryptoSymbol,
    String? imageUrl,
  }) async {
    selectedCrypto.value = cryptoName;
    selectedCryptoSymbol.value = cryptoSymbol;
    cryptoImageUrl.value = imageUrl ?? "";

    // Reset previous data
    exchangeRate.value = 0.0;
    cryptoAmount.value = 0.0;
    rateError.value = "";

    await fetchExchangeRate();
    notifyListeners();
  }

  /// Fetches the current exchange rate for the selected cryptocurrency
  Future<void> fetchExchangeRate() async {
    if (selectedCryptoSymbol.value.isEmpty) return;

    isLoadingRate.value = true;
    rateError.value = "";
    notifyListeners();

    try {
      final currencyPair = "${selectedCryptoSymbol.value.toLowerCase()}ngn";
      final rateData = await _cryptoMarketApi.getTicker(currencyPair);

      if (rateData.isNotEmpty) {
        final rate = _extractRateFromResponse(rateData);

        if (rate > 0) {
          exchangeRate.value = rate;
          if (numAmount > 0) {
            cryptoAmount.value = numAmount / exchangeRate.value;
          }
        } else {
          rateError.value = "Invalid rate received from API";
        }
      } else {
        rateError.value = "Failed to fetch exchange rate";
      }
    } catch (e) {
      rateError.value = "Error fetching exchange rate: $e";
    } finally {
      isLoadingRate.value = false;
      notifyListeners();
    }
  }

  /// Generates a deposit address for the selected cryptocurrency
  Future<void> generateDepositAddress() async {
    startLoader();
    rateError.value = "";

    try {
      // Validate authentication
      final isAuthenticated = await _authenticationRepo.isAuthenticated();
      if (!isAuthenticated) {
        throw Exception("User not authenticated");
      }

      // Get user details and quidax ID
      final quidaxUserId = await _getQuidaxUserId();

      // Fetch user wallets
      final walletResponse =
          await _cryptoMarketApi.fetchUserWallets(quidaxUserId);

      if (walletResponse.success != true || walletResponse.data == null) {
        throw Exception(
            "Failed to fetch user wallets: ${walletResponse.message}");
      }

      // Find crypto wallet address
      final address = findCryptoWalletAddress(walletResponse.data);

      if (address.isEmpty) {
        throw Exception(
            "No deposit address found for ${selectedCryptoSymbol.value}");
      }

      depositAddress.value = address;
    } catch (e) {
      rateError.value = "Failed to get deposit address: $e";
      depositAddress.value = "";
    } finally {
      stopLoader();
      notifyListeners();
    }
  }

  /// Monitors the status of a cryptocurrency transaction
  Future<void> monitorTransactionStatus(String txId) async {
    transactionId.value = txId;
    transactionStatus.value = "confirming";
    notifyListeners();

    try {
      // TODO: Implement actual transaction monitoring
      // This should poll your backend API or blockchain explorer
      await Future.delayed(const Duration(seconds: 3));
      transactionStatus.value = "confirmed";
    } catch (e) {
      transactionStatus.value = "failed";
    } finally {
      notifyListeners();
    }
  }

  /// ✅ Checks if a deposit has been received to the generated address
  Future<bool> checkDepositConfirmed() async {
    try {
      final quidaxUserId = await _getQuidaxUserId();
      final walletResponse =
          await _cryptoMarketApi.fetchUserWallets(quidaxUserId);

      if (walletResponse.success != true || walletResponse.data == null) {
        return false;
      }

      final walletList = _parseWalletData(walletResponse.data);
      final targetSymbol = selectedCryptoSymbol.value.toLowerCase();
      final targetAddress = depositAddress.value;

      for (final wallet in walletList) {
        if (wallet is Map<String, dynamic>) {
          final currency = wallet['currency']?.toString().toLowerCase();
          final address = wallet['deposit_address']?.toString();
          final balance =
              double.tryParse(wallet['balance']?.toString() ?? "0") ?? 0.0;

          if (currency == targetSymbol &&
              address == targetAddress &&
              balance > 0.0) {
            debugPrint("✅ Deposit detected: $balance $currency at $address");
            return true;
          }
        }
      }
    } catch (e) {
      debugPrint("❌ Error during deposit confirmation check: $e");
    }

    return false;
  }

  /// Resets all crypto-related state to default values
  void resetCryptoState() {
    selectedCrypto.value = "Bitcoin";
    selectedCryptoSymbol.value = "BTC";
    cryptoImageUrl.value = "";
    cryptoAmount.value = 0.0;
    exchangeRate.value = 0.0;
    isLoadingRate.value = false;
    rateError.value = "";
    depositAddress.value = "";
    transactionId.value = "";
    transactionStatus.value = "pending";
    notifyListeners();
  }

  // Private helper methods

  /// Retrieves the quidax user ID for the authenticated user
  Future<String> _getQuidaxUserId() async {
    final userResponse = await _userApi.getUserDetails();

    if (!userResponse.isSuccess) {
      throw Exception("Failed to fetch user details: ${userResponse.message}");
    }

    final quidaxUserId = userResponse.data?['quidax_user_id'];

    if (quidaxUserId == null || quidaxUserId.toString().isEmpty) {
      throw Exception("Quidax user ID not found for user");
    }

    return quidaxUserId;
  }

  /// Extracts exchange rate from API response data
  double _extractRateFromResponse(Map<String, dynamic> data) {
    // Try ticker object first
    if (data.containsKey('ticker') && data['ticker'] is Map<String, dynamic>) {
      final ticker = data['ticker'] as Map<String, dynamic>;

      for (String field in ['last', 'sell', 'buy', 'open']) {
        final value = ticker[field];

        if (value is num && value > 0) {
          return value.toDouble();
        } else if (value is String && value.isNotEmpty) {
          final parsed = double.tryParse(value) ?? 0.0;
          if (parsed > 0) return parsed;
        }
      }
    }

    // Try top-level fields
    for (String field in ['price', 'rate', 'last', 'current_price']) {
      final value = data[field];

      if (value is num && value > 0) {
        return value.toDouble();
      } else if (value is String && value.isNotEmpty) {
        final parsed = double.tryParse(value) ?? 0.0;
        if (parsed > 0) return parsed;
      }
    }

    return 0.0;
  }

  /// Finds the deposit address for the selected cryptocurrency
  String findCryptoWalletAddress(dynamic walletData) {
    final targetCurrency = selectedCryptoSymbol.value.toLowerCase();
    final walletList = _parseWalletData(walletData);

    for (final wallet in walletList) {
      if (wallet is! Map<String, dynamic>) continue;

      final currency = wallet['currency']?.toString().toLowerCase();
      final address = wallet['deposit_address']?.toString();
      final isCrypto = wallet['is_crypto'] == true;
      final blockchainEnabled = wallet['blockchain_enabled'] == true;

      if (currency == targetCurrency &&
          isCrypto &&
          blockchainEnabled &&
          _isValidAddress(address)) {
        return address!;
      }
    }

    return '';
  }

  /// Parses wallet data from various response formats
  List<dynamic> _parseWalletData(dynamic walletData) {
    if (walletData is String) {
      try {
        final parsed = jsonDecode(walletData);
        if (parsed is List) return parsed;
        if (parsed is Map && parsed['data'] is List) return parsed['data'];
      } catch (e) {
        return [];
      }
    }

    if (walletData is List) return walletData;

    if (walletData is Map) {
      if (walletData['data'] is List) return walletData['data'];
      if (walletData['wallets'] is List) return walletData['wallets'];
    }

    return [];
  }

  /// Validates if an address string is valid
  bool _isValidAddress(String? address) {
    return address != null &&
        address.isNotEmpty &&
        address != 'null' &&
        address.length > 10;
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }
}
