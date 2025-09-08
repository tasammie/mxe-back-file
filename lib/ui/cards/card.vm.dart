import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/model/card-response.dart';
import 'package:mxe_mobile/core/model/request/card-request.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
import 'package:mxe_mobile/widgets/select-currency-bottomsheet.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class CardViewModel extends BaseViewModel {
  // Dependencies
  final TransactionsApiService _transactionsApi =
      getIt<TransactionsApiService>();
  final UserApiService _userApi = getIt<UserApiService>();
  final FinanceViewModel _financeVM = getIt<FinanceViewModel>();
  final AuthenticationRepository _authRepo = getIt<AuthenticationRepository>();

  // Card Creation State
  final ValueNotifier<Color> cardColor = ValueNotifier(const Color(0xff0D0D0D));
  final TextEditingController amountController = TextEditingController();
  String? cardName;
  num cardAmount = 0;
  Currency? fundingSource;

  // Wallet State
  final ValueNotifier<Map<Currency, double>> walletBalances = ValueNotifier({});

  // Transaction State
  final ValueNotifier<List<Map<String, dynamic>>> transactions =
      ValueNotifier([]);
  final ValueNotifier<bool> isLoadingTransactions = ValueNotifier(false);

  // UI State
  final ValueNotifier<bool> isTransactionLoading = ValueNotifier(false);

  // Constants
  static const List<Color> cardColors = [
    Color(0xff0D0D0D),
    Color(0xff7257FF),
    Color(0xffF82B60),
    Color(0xffFF08C2),
    Color(0xff7752C4),
    Color(0xff0680EE),
    Color(0xffE6BF00),
    Color(0xff2C4866),
    Color(0xff30B651),
  ];

  // Getters
  List<Color> get availableColors => cardColors;
  // bool get isValidInputs => cardAmount > 0 && fundingSource != null;
  bool get isValidInputs => cardName?.isNotEmpty ?? false;
  bool get hasCard => appCache.cardModel?.value != null;

  @override
  void dispose() {
    amountController.dispose();
    cardColor.dispose();
    walletBalances.dispose();
    transactions.dispose();
    isLoadingTransactions.dispose();
    isTransactionLoading.dispose();
    super.dispose();
  }

  // Setters
  void setCardName(String value) {
    cardName = value.trim();
    notifyListeners();
  }

  void setAmount(String value) {
    cardAmount = num.tryParse(value) ?? 0;
    notifyListeners();
  }

  void setFundingSource(Currency currency) {
    fundingSource = currency;
    notifyListeners();
  }

  void setCardColor(Color color) {
    cardColor.value = color;
    notifyListeners();
  }

  // Debug helper
  void debugTransactionState() {
    debugPrint("=== TRANSACTION DEBUG STATE ===");
    debugPrint("Transactions count: ${transactions.value.length}");
    debugPrint("Cached Card ID: ${appCache.cachedCardId}");
    debugPrint("Card Model exists: ${appCache.cardModel?.value != null}");
    debugPrint("===============================");
  }

  /// Create virtual card
  Future<ResModel?> createCard() async {
    if (!isValidInputs) {
      showCustomToast("Please fill all required fields");
      return null;
    }

    dropKeyboard();
    startLoader();

    try {
      final userId = await _authRepo.getUserId();
      debugPrint("🔍 Creating card for user: $userId");
      debugPrint("🔍 Card name: $cardName");
      debugPrint("🔍 Card color: ${cardColor.value.value}");
      debugPrint("🔍 Design index: ${cardColors.indexOf(cardColor.value)}");

      final request = CreateCardReq(
        nameOnCard: cardName,
        cardColor: cardColor.value.value.toString(),
        design: cardColors.indexOf(cardColor.value).toString(),
        userId: userId,
      );

      debugPrint("🔍 Request data: ${request.toJson()}");
      final response = await _transactionsApi.createCard(request: request);
      debugPrint("🔍 API Response: ${response.toJson()}");

      if (response.isSuccessful || response.responseCode == '000') {
        showCustomToast("Virtual card created successfully!");

        final cardId = response.data?['cardId'] ?? response.data?['_id'];
        if (cardId != null) {
          debugPrint("🔍 Card created with ID: $cardId");
          await getUserCardDetails(cardId);
          navigationService.navigateToReplace(Routes.manageCardRoute);
        } else {
          debugPrint("⚠️ No card ID returned in response");
          showCustomToast("Card created but ID not found. Please refresh.");
        }
        return response;
      } else {
        debugPrint("❌ Card creation failed: ${response.message}");
        showCustomToast(response.message ?? "Failed to create card");
        return response;
      }
    } catch (e) {
      debugPrint("❌ Card creation error: $e");
      showCustomToast("Failed to create card: ${e.toString()}");
      return null;
    } finally {
      stopLoader();
    }
  }

  /// Get wallet balances
  Future<void> getWalletBalances() async {
    try {
      final response = await _userApi.getUserDetails();

      if (response.success ?? false) {
        final user = response.data;
        walletBalances.value = {
          Currency.ngn: (user?['walletBalanceNGN'] ?? 0.0).toDouble(),
        };
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching wallet balances: $e");
      showCustomToast("Error fetching wallet balances");
    }
  }

  /// Get user card details
  Future<Map<String, dynamic>> getUserCardDetails(String? cardId,
      {bool includeTransactions = false}) async {
    startLoader();

    try {
      String? midenCardId = cardId;

      // Get card ID from user data if not provided
      if (midenCardId?.isEmpty ?? true) {
        final userResponse = await _transactionsApi.getUser();
        if (!userResponse.isSuccess || userResponse.data == null) {
          throw Exception("Failed to fetch user details");
        }

        // Check for different possible card ID field names
        midenCardId = userResponse.data['miden_card_id'] ??
            userResponse.data['cardId'] ??
            userResponse.data['virtualCardId'];

        if (midenCardId?.isEmpty ?? true) {
          debugPrint("❌ No virtual card found in user data");
          debugPrint(
              "Available user data fields: ${userResponse.data.keys.toList()}");
          showCustomToast(
              "No virtual card found. Please create a virtual card first.");
        }
      }

      if (midenCardId == null) {
        throw Exception(
            "No virtual card found. Please create a virtual card first.");
      }

      final response = await _transactionsApi.getCardDetails(
          midenCardId, includeTransactions);
      final cardData = response.data;

      if (response.isSuccess &&
          cardData != null &&
          cardData is Map<String, dynamic>) {
        // Cache card data
        appCache.cachedCardId = midenCardId;
        appCache.cardModel = ValueNotifier(CardModel.fromJson(cardData));

        debugPrint("✅ Card details loaded successfully");
        notifyListeners();
        return cardData;
      } else {
        throw Exception(response.message ?? "Invalid card data received");
      }
    } catch (e) {
      debugPrint("❌ Card details error: $e");
      showCustomToast(e.toString());
      return {};
    } finally {
      stopLoader();
    }
  }

  /// Top up card
  Future<ResModel> topUpCard({required num amount, required String pin}) async {
    if (isTransactionLoading.value) {
      return ResModel(
          message: "Transaction already in progress", statusCode: 429);
    }

    if (amount <= 0 || pin.isEmpty) {
      return ResModel(message: "Invalid amount or PIN", statusCode: 400);
    }

    isTransactionLoading.value = true;
    startLoader();

    try {
      final cardId = await _getCardId();
      if (cardId == null) {
        return ResModel(message: "No virtual card found", statusCode: 404);
      }

      final response = await _transactionsApi.topUpCard(
        cardId: cardId,
        pin: pin,
        amount: amount,
        walletCurrency: "NGN",
      );

      if (response.isSuccess) {
        await _refreshCardData();
        showCustomToast(
            "Top-up successful! ₦${amount.toStringAsFixed(2)} added to your card");
      }

      return response;
    } catch (e) {
      debugPrint("❌ Top-up error: $e");
      return ResModel(message: e.toString(), statusCode: 500);
    } finally {
      stopLoader();
      isTransactionLoading.value = false;
    }
  }

  /// Withdraw from card
  Future<ResModel> withdrawFromCard(
      {required num amount,
      required String pin,
      required String reason}) async {
    if (isTransactionLoading.value) {
      return ResModel(
          message: "Transaction already in progress", statusCode: 429);
    }

    if (amount <= 0 || pin.isEmpty || reason.isEmpty) {
      return ResModel(
          message: "Invalid amount, PIN, or reason", statusCode: 400);
    }

    isTransactionLoading.value = true;
    startLoader();

    try {
      final cardId = await _getCardId();
      if (cardId == null) {
        return ResModel(message: "No virtual card found", statusCode: 404);
      }

      // Check balance
      final availableBalance = appCache.cardModel?.value?.availableBalance ?? 0;
      if (amount > availableBalance) {
        showCustomToast(
            "Insufficient balance. Available: \$${availableBalance.toStringAsFixed(2)}");
        return ResModel(message: "Insufficient card balance", statusCode: 400);
      }

      final response = await _transactionsApi.withdrawFromCard(
        cardId: cardId,
        pin: pin,
        amount: amount,
        reason: reason,
      );

      if (response.isSuccess) {
        await _refreshCardData();
        showCustomToast(
            "Withdrawal successful! \$${amount.toStringAsFixed(2)} moved to your wallet");
      } else {
        showCustomToast(response.message ?? "Withdrawal failed");
      }

      return response;
    } catch (e) {
      debugPrint("❌ Withdrawal error: $e");
      showCustomToast("An error occurred during withdrawal");
      return ResModel(message: e.toString(), statusCode: 500);
    } finally {
      stopLoader();
      isTransactionLoading.value = false;
    }
  }

  /// Get card transaction history
  Future<void> getCardTransactionHistory() async {
    try {
      final cardId = await _getCardId();
      if (cardId == null) {
        debugPrint("❌ No card ID available");
        return;
      }

      debugPrint("🔍 Final Card ID to use: $cardId");

      // Clear existing transactions
      transactions.value = [];
      notifyListeners();

      debugPrint("🔍 About to call getCardTransactionsSimple with ID: $cardId");
      final newTransactions =
          await _transactionsApi.getCardTransactionsSimple(cardId: cardId);

      debugPrint("🔍 API returned ${newTransactions.length} transactions");

      transactions.value = List<Map<String, dynamic>>.from(newTransactions);

      debugPrint(
          "✅ Transactions Successfully Set in ValueNotifier: ${transactions.value.length} items");
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Transaction history error: $e");
      transactions.value = [];
      notifyListeners();
      showCustomToast("Failed to load transactions");
    }
  }

  /// Freeze card
  Future<void> freezeCard({bool shouldPop = true}) async {
    dropKeyboard();
    startLoader();

    try {
      final cardId = await _getCardId();
      if (cardId == null) {
        throw Exception("No valid card ID found");
      }

      final response = await _transactionsApi.toggleCardStatus(
          cardId: cardId, activate: false);

      if (response.isSuccess) {
        await getUserCardDetails(cardId, includeTransactions: true);
        showCustomToast("Card frozen successfully");

        if (shouldPop) {
          navigationService.goBack();
        }
      } else {
        throw Exception(response.message ?? "Failed to freeze card");
      }
    } catch (e) {
      debugPrint("❌ Error freezing card: $e");
      showCustomToast(e.toString());
    } finally {
      stopLoader();
    }
  }

  /// Unfreeze card
  Future<void> unfreezeCard({bool shouldPop = true}) async {
    dropKeyboard();
    startLoader();

    try {
      final cardId = await _getCardId();
      if (cardId == null) {
        throw Exception("No valid card ID found");
      }

      final response = await _transactionsApi.toggleCardStatus(
          cardId: cardId, activate: true);

      if (response.isSuccess) {
        await getUserCardDetails(cardId, includeTransactions: true);
        showCustomToast("Card activated successfully");

        if (shouldPop) {
          navigationService.goBack();
        }
      } else {
        throw Exception(response.message ?? "Failed to activate card");
      }
    } catch (e) {
      debugPrint("❌ Error activating card: $e");
      showCustomToast(e.toString());
    } finally {
      stopLoader();
    }
  }

  /// Delete card
  Future<void> deleteCard({bool shouldPop = true}) async {
    dropKeyboard();
    startLoader();

    try {
      final cardId = await _getCardId();
      final cardBalance = appCache.cardModel?.value?.availableBalance ?? 0;

      if (cardId == null) {
        throw Exception("No valid card ID found");
      }

      final response = await _transactionsApi.deleteCard(cardId: cardId);

      if (response.isSuccess) {
        // Clear cached data
        _clearCardData();

        // Refresh wallet balances
        await getWalletBalances();
        await _financeVM.getWalletBalance();

        // Show appropriate success message
        if (cardBalance > 0) {
          showCustomToast(
              "Card deleted successfully! \$${cardBalance.toStringAsFixed(2)} converted and added to your NGN wallet");
        } else {
          showCustomToast("Card deleted successfully");
        }

        if (shouldPop) {
          navigationService.goBack();
        }

        navigationService.navigateToReplace(Routes.cardHomePageRoute);
      } else {
        throw Exception(response.message ?? "Failed to delete card");
      }
    } catch (e) {
      debugPrint("❌ Error deleting card: $e");
      showCustomToast(e.toString());
    } finally {
      stopLoader();
    }
  }

  // Private Methods
  Future<String?> _getCardId() async {
    // Try cached first
    if (appCache.cachedCardId?.isNotEmpty ?? false) {
      return appCache.cachedCardId;
    }

    // Fetch from API
    final userResponse = await _transactionsApi.getUser();
    if (userResponse.isSuccess && userResponse.data != null) {
      // Check for different possible card ID field names
      final cardId = userResponse.data['miden_card_id'] ??
          userResponse.data['cardId'] ??
          userResponse.data['virtualCardId'];

      if (cardId?.isNotEmpty ?? false) {
        appCache.cachedCardId = cardId;
        return cardId;
      }
    }

    return null;
  }

  Future<void> _refreshCardData() async {
    await Future.wait([
      getUserCardDetails(null, includeTransactions: true),
      getWalletBalances(),
      _financeVM.getWalletBalance(),
    ]);
  }

  void _clearCardData() {
    appCache.cachedCardId = null;
    appCache.cardModel = null;
    transactions.value = [];
    notifyListeners();
  }
}
