
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/model/banks-response.dart';
import 'package:mxe_mobile/core/services/web-services/crypto-api-file.dart';
import 'package:mxe_mobile/core/services/user.service.dart';
import 'package:mxe_mobile/core/services/navigation_service.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart'
    show SuccessData;

enum WithdrawalMethod { wallet, bank }

class SwapViewModel extends BaseViewModel {
  final CryptoMarketApiService cryptoMarketApi =
      getIt<CryptoMarketApiService>();
  final UserService userService = getIt<UserService>();
  final NavigationService navigationService = getIt<NavigationService>();

  // Transaction data
  String fromCurrency = 'BTC';
  String toCurrency = 'NGN';
  double fromAmount = 0.0;
  double toAmount = 0.0;
  double rate = 0.0;
  double fee = 0.0;
  String refundAddress = '';
  String transactionId = '';
  String cryptoImageUrl = '';
  String? estimatedTime = '30 minutes';

  WithdrawalMethod _withdrawalMethod = WithdrawalMethod.wallet;
  BankAccountDetails? selectedBankAccount;

  int currentStep = 0;
  String transactionStatus = '';

  // Getters
  WithdrawalMethod get withdrawalMethod => _withdrawalMethod;
  bool get canContinue => fromAmount > 0;

  // Setters
  void setWithdrawalMethod(WithdrawalMethod method) {
    _withdrawalMethod = method;
    notifyListeners();
  }

  void setEstimatedTime(String time) {
    estimatedTime = time;
    notifyListeners();
  }

  void setRefundAddress(String address) {
    refundAddress = address;
    notifyListeners();
  }

  void setBankAccount(BankAccountDetails? bankAccount) {
    selectedBankAccount = bankAccount;
    notifyListeners();
  }

  String getWithdrawalMethodLabel() {
    switch (_withdrawalMethod) {
      case WithdrawalMethod.bank:
        return selectedBankAccount != null
            ? '${selectedBankAccount!.displayText}'
            : 'Bank Account';
      case WithdrawalMethod.wallet:
      default:
        return 'Withdraw to NGN Wallet';
    }
  }

  String getStepTitle() {
    switch (currentStep) {
      case 0:
        return 'Choose Asset';
      case 1:
        return 'Withdrawal';
      case 2:
        return 'Confirmation';
      case 3:
        return 'Success'; 
      default:
        return 'Swap';
    }
  }

  set withdrawalMethod(WithdrawalMethod? method) {
    if (method != null) {
      _withdrawalMethod = method;
      notifyListeners();
    }
  }

  Future<void> calculateSwapAmount() async {
    startLoader();
    try {
      final currencyPair =
          "${fromCurrency.toLowerCase()}${toCurrency.toLowerCase()}";
      fee = toAmount * 0.017;
      toAmount -= fee;
      notifyListeners();
    } catch (e) {
      debugPrint("Error calculating swap: $e");
      showCustomToast("Failed to calculate conversion rate");
    } finally {
      stopLoader();
    }
  }

  Future<bool> initiateSwap() async {
    startLoader();
    try {
      final userCreds = userService.userCredentials.value;
      if (userCreds?.id == null || userCreds!.id!.isEmpty) {
        debugPrint("User not logged in");
        showCustomToast("Please log in to continue");
        return false;
      }

      final requestBody = <String, dynamic>{
        'amount': fromAmount,
        'currency': fromCurrency.toLowerCase(),
        'userId': userCreds.id!,
        'refunAddress': refundAddress,
      };

      if (_withdrawalMethod == WithdrawalMethod.bank &&
          selectedBankAccount != null) {
        requestBody.addAll(selectedBankAccount!.toApiFormat());
      }

      debugPrint("🚀 Initiating swap with request: $requestBody");
      final response = await cryptoMarketApi.swapCrypto(requestBody);
      debugPrint("📡 Raw swap response: $response");

      if (response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>?;

        if (data != null) {
          // Get OrderID from response
          transactionId = data['orderId'] ?? '';
          transactionStatus = 'completed'; // Mark as completed immediately

          debugPrint("✅ Swap completed successfully. OrderId: $transactionId");

          // Navigate to success page using your navigation service
          navigationService.navigateToReplace(
            Routes.transactionSuccessPageRoute,
            argument: SuccessData(
              amount: '$fromAmount ${fromCurrency.toUpperCase()}',
              title: "Your Crypto Swap was Successful",
              transType: "Crypto Swap",
              recipient: getWithdrawalMethodLabel(),
              subTitle: "Order ID: $transactionId",
            ),
          );

          return true;
        } else {
          debugPrint("❌ Missing data object in response");
          showCustomToast("Invalid response from server");
          return false;
        }
      } else {
        final errorMessage = response['message'] ?? "Swap initiation failed";
        debugPrint("❌ Backend error: $errorMessage");

        if (errorMessage.contains("Insufficient balance")) {
          showCustomToast(
              "Insufficient balance. Please add funds to your wallet.");
        } else {
          showCustomToast(errorMessage);
        }
        return false;
      }
    } catch (e) {
      debugPrint("💥 Exception in initiateSwap: $e");
      showCustomToast("Failed to initiate swap. Please try again.");
      return false;
    } finally {
      stopLoader();
    }
  }

  void nextStep() {
    if (currentStep < 3) {
      currentStep++;
      debugPrint("➡️ Moving to step: $currentStep");
      notifyListeners();
    }
  }

  void previousStep() {
    if (currentStep > 0) {
      currentStep--;
      debugPrint("⬅️ Moving to step: $currentStep");
      notifyListeners();
    }
  }

  void resetSwap() {
    debugPrint("🔄 Resetting swap state");
    currentStep = 0;
    fromAmount = 0.0;
    toAmount = 0.0;
    refundAddress = '';
    _withdrawalMethod = WithdrawalMethod.wallet;
    selectedBankAccount = null;
    transactionId = '';
    transactionStatus = '';
    notifyListeners();
  }

  // Helper method to get receipt data for Step 3
  Map<String, dynamic> getReceiptData() {
    return {
      'orderId': transactionId,
      'amount': fromAmount,
      'currency': fromCurrency.toUpperCase(),
      'withdrawalMethod': getWithdrawalMethodLabel(),
      'timestamp': DateTime.now(),
    };
  }
}
