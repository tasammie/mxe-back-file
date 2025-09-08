// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/enum/bills-enum.dart';
// import 'package:mxe_mobile/core/model/request/bills-request.dart';
// import 'package:mxe_mobile/core/services/auth-repository.dart';
// import 'package:mxe_mobile/core/services/bills-repository.dart';
// import 'package:mxe_mobile/core/services/web-services/beneficiary-api.dart';
// import 'package:mxe_mobile/core/services/web-services/bill-services.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/widgets/toast.dart';
// import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

// /// Simplified Airtime ViewModel - UI state only, data handled by BillsService
// class BuyAirtimeViewModel extends BaseViewModel {
//   final BillsService billsService = BillsService();
//   final FinanceViewModel financeVM = getIt<FinanceViewModel>();
//   final bills =
//       getIt<BillsRepository>(); // Add BillsRepository for data persistence

//   // Controllers
//   final TextEditingController phoneNumberController = TextEditingController();
//   final TextEditingController amountController = TextEditingController();
//   final TextEditingController beneficiaryNameController =
//       TextEditingController();

//   // UI State
//   String? phone;
//   String? beneficiaryName;
//   num amount = 0;
//   ValueNotifier<NetworkProvider?> network = ValueNotifier(null);
//   ValueNotifier<bool> saveBeneficiary = ValueNotifier(false);

//   // Providers state
//   ValueNotifier<List<BillService>> airtimeProviders = ValueNotifier([]);
//   bool isLoadingProviders = false;

//   // Validation
//   bool get hasPhone => phone.isNotNullNorEmpty && phone!.length > 10;
//   bool get hasNetwork => network.value?.code.isNotEmpty ?? false;
//   bool get hasAmount => amount > 0;
//   bool get isValidInputs => hasPhone && hasNetwork && hasAmount;

//   /// Initialize - load providers with instant cached data
//   Future<void> init() async {
//     try {
//       isLoadingProviders = true;
//       notifyListeners();

//       // Initialize finance data FIRST to ensure balance is loaded
//       debugPrint('🏦 Initializing FinanceViewModel...');
//       await financeVM.init();

//       // Get providers (returns cached data instantly, refreshes in background)
//       final providers = await billsService.getAirtimeProviders();
//       airtimeProviders.value = providers;

//       isLoadingProviders = false;
//       notifyListeners();
//     } catch (e) {
//       debugPrint('Error initializing airtime providers: $e');
//       isLoadingProviders = false;
//       showCustomToast('Failed to load network providers');
//       notifyListeners();
//     }
//   }

//   /// Manual refresh for pull-to-refresh
//   Future<void> refreshProviders() async {
//     try {
//       billsService.clearCaches();
//       await init();
//       showCustomToast('Providers refreshed');
//     } catch (e) {
//       showCustomToast('Failed to refresh providers');
//     }
//   }

//   // Input setters
//   void setPhone(String? p, {bool useController = false, String? providerCode}) {
//     // Format phone number to ensure 11 digits with leading zero
//     phone = p != null ? formatPhoneNumber(p) : null;
//     if (useController && phone != null) {
//       phoneNumberController.text = phone!;
//     }

//     // 🎯 Auto-select provider if provided (for beneficiary selection)
//     if (providerCode != null && airtimeProviders.value.isNotEmpty) {
//       final matchingProvider = airtimeProviders.value.firstWhere(
//         (provider) =>
//             provider.code == providerCode ||
//             provider.displayName?.toLowerCase() == providerCode.toLowerCase(),
//         orElse: () => airtimeProviders.value.first,
//       );

//       final meta = networkMetas.firstWhere(
//         (e) =>
//             e.key.toUpperCase() ==
//             matchingProvider.displayName?.toUpperCase().trim(),
//         orElse: () =>
//             NetworkMeta(key: "UNKNOWN", image: "unknown", color: Colors.grey),
//       );

//       network.value = NetworkProvider(
//         name: matchingProvider.name ?? "",
//         code: matchingProvider.code ?? "",
//         displayName: matchingProvider.displayName ?? "",
//         image: meta.image,
//       );

//       debugPrint(
//           '🎯 Auto-selected provider: ${matchingProvider.displayName} for phone: $phone');
//     }

//     notifyListeners();
//   }

//   // Helper function to format phone number
//   String formatPhoneNumber(dynamic phoneNumber) {
//     String phone = phoneNumber.toString();

//     // If it's 10 digits, add leading zero
//     if (phone.length == 10 && !phone.startsWith('0')) {
//       phone = '0$phone';
//     }

//     return phone;
//   }

//   void setAmount(String v) {
//     amount = num.tryParse(v) ?? 0;
//     notifyListeners();
//   }

//   void setBeneficiaryName(String v) {
//     beneficiaryName = v;
//     notifyListeners();
//   }

//   /// Save current form data (called by UI before navigation)
//   void save() {
//     // Save to BillsRepository for persistence across pages
//     bills.beneficiaryName = beneficiaryName;
//     bills.saveBeneficiary = saveBeneficiary.value;
//     bills.phone = phoneNumberController.text;
//     bills.amount = num.tryParse(amountController.text) ?? 0;
//     bills.networkProvider = network.value;

//     debugPrint(
//         '💾 Saved airtime data to repository: Phone=${bills.phone}, Amount=${bills.amount}, Network=${bills.networkProvider?.name}');
//   }

//   /// Get/restore saved data (called by review page)
//   void get() {
//     // Restore data from BillsRepository
//     beneficiaryName = bills.beneficiaryName;
//     saveBeneficiary.value = bills.saveBeneficiary ?? false;
//     phone = bills.phone;
//     amount = bills.amount ?? 0;
//     network.value = bills.networkProvider ??
//         NetworkProvider(
//           name: "",
//           code: "",
//           displayName: "",
//           image: "unknown",
//         );

//     // Update controllers
//     phoneNumberController.text = phone ?? '';
//     amountController.text = amount > 0 ? amount.toString() : '';
//     beneficiaryNameController.text = beneficiaryName ?? '';

//     debugPrint(
//         '📥 Retrieved airtime data from repository: Phone=$phone, Amount=$amount, Network=${network.value?.name}');
//     notifyListeners();
//   }

//   /// Validate balance and return error message if insufficient
//   String? validateBalance() {
//     final currentBalance = financeVM.walletBalanceNGN.value;

//     debugPrint(
//         '🔍 REAL-TIME BALANCE CHECK: Amount=$amount, Balance=$currentBalance');

//     if (amount > 0 && amount > currentBalance) {
//       debugPrint('❌ Real-time balance check FAILED');
//       return 'Insufficient balance. Available: NGN ${currentBalance.formatMoney}';
//     }
//     debugPrint('✅ Real-time balance check PASSED');
//     return null;
//   }

//   /// Validate balance (boolean version)
//   Future<bool> hasSufficientBalance() async {
//     debugPrint('🔍 BALANCE CHECK STARTED');
//     debugPrint('💰 Amount to pay: $amount');
//     debugPrint(
//         '💳 Current cached balance: ${financeVM.walletBalanceNGN.value}');

//     // Refresh balance from API
//     await financeVM.getWalletBalance();
//     final currentBalance = financeVM.walletBalanceNGN.value;

//     debugPrint('💳 Balance after refresh: $currentBalance');
//     debugPrint(
//         '📊 Comparison: $amount <= $currentBalance = ${amount <= currentBalance}');

//     if (amount <= currentBalance) {
//       debugPrint('✅ Balance check PASSED');
//       return true;
//     } else {
//       debugPrint('❌ Balance check FAILED');
//       debugPrint('💸 Shortfall: ${amount - currentBalance}');
//       showCustomToast(
//           'Insufficient balance for this transaction. Available: ₦${currentBalance.toStringAsFixed(2)}');
//       return false;
//     }
//   }

// // Add this method to your BuyAirtimeViewModel class:
// Future<void> saveAirtimeBeneficiary() async {
//   if (beneficiaryName == null || beneficiaryName!.isEmpty) {
//     debugPrint('❌ No beneficiary name provided');
//     return;
//   }

//   try {
//     debugPrint('💾 Saving airtime beneficiary: $beneficiaryName for $phone');

//     final userId = await getIt<AuthenticationRepository>().getUserId();
//     final beneficiaryApi = getIt<BeneficiaryApiService>();

//     final request = AirtimeAndDataBeneficiary(
//       userId: userId,
//       name: beneficiaryName,
//       provider: network.value?.displayName ?? network.value?.name, // Use display name
//       phoneNumber: phone,
//     );

//     final response = await beneficiaryApi.saveAirtimeAndDataBeneficiary(request: request);

//     if (response.success ?? false) {
//       debugPrint('✅ Airtime beneficiary saved successfully');
//       showCustomToast("Beneficiary Added", success: true);
//     } else {
//       debugPrint('❌ Failed to save airtime beneficiary: ${response.message}');
//       showCustomToast(response.message ?? 'Failed to save beneficiary');
//     }
//   } catch (e) {
//     debugPrint('❌ Error saving airtime beneficiary: $e');
//     showCustomToast('Failed to save beneficiary');
//   }
// }

//   /// Purchase airtime
//   Future<bool> buyAirtime() async {
//     // Validation
//     if (!isValidInputs) {
//       showCustomToast('Please complete all required fields');
//       return false;
//     }

//     if (!await hasSufficientBalance()) {
//       return false;
//     }

//     dropKeyboard();
//     // startLoader();

//     try {
//       final userId = await getIt<AuthenticationRepository>().getUserId();
//       final selectedNetwork = network.value!;

//       final request = AirtimeRequest(
//         providerId: selectedNetwork.code,
//         amount: amount,
//         phoneNumber: phone,
//         transactionPin: userService.transactionPin,
//         userid: userId,
//       );

//       final success = await billsService.purchaseAirtime(request);

//       if (success) {
//         // Refresh wallet balance in background
//         financeVM.getWalletBalance();

//         await navigationService.navigateToReplace(
//           Routes.transactionSuccessPageRoute,
//           argument: SuccessData(
//             amount: 'NGN ${amount.toString()}',
//             rawAmount: amount.toString(),
//             title: "Airtime Purchase Successful",
//             transType: "Airtime Top-up",
//             recipient: phone!,
//             subTitle:
//                 "You have successfully purchased NGN $amount airtime on $phone",
//           ),
//         );
//         return true;
//       } else {
//         showCustomToast('Transaction failed. Please try again.');
//         return false;
//       }
//     } catch (e) {
//       debugPrint('Airtime purchase error: $e');
//       showCustomToast('Transaction failed. Please try again.');
//       return false;
//       // } finally {
//       //   stopLoader();
//     }
//   }

//   /// Force UI refresh (called by UI when needed)
//   void refresh() {
//     notifyListeners();
//   }

//   @override
//   void dispose() {
//     phoneNumberController.dispose();
//     amountController.dispose();
//     beneficiaryNameController.dispose();
//     network.dispose();
//     saveBeneficiary.dispose();
//     airtimeProviders.dispose();
//     super.dispose();
//   }
// }

import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/bills-repository.dart';
import 'package:mxe_mobile/core/services/firebase-service.dart';
import 'package:mxe_mobile/core/services/web-services/beneficiary-api.dart';
import 'package:mxe_mobile/core/services/web-services/bill-services.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

/// Simplified Airtime ViewModel - UI state only, data handled by BillsService
class BuyAirtimeViewModel extends BaseViewModel {
  final BillsService billsService = BillsService();
  final FinanceViewModel financeVM = getIt<FinanceViewModel>();
  final bills = getIt<BillsRepository>();
  final beneficiaryApi =
      getIt<BeneficiaryApiService>(); // Add BeneficiaryApiService

  // Controllers
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController beneficiaryNameController =
      TextEditingController();

  // UI State
  String? phone;
  String? beneficiaryName;
  num amount = 0;
  ValueNotifier<NetworkProvider?> network = ValueNotifier(null);
  ValueNotifier<bool> saveBeneficiary = ValueNotifier(false);

  // Providers state
  ValueNotifier<List<BillService>> airtimeProviders = ValueNotifier([]);
  bool isLoadingProviders = false;

  // Validation
  bool get hasPhone => phone.isNotNullNorEmpty && phone!.length > 10;
  bool get hasNetwork => network.value?.code.isNotEmpty ?? false;
  bool get hasAmount => amount > 0;
  bool get isValidInputs => hasPhone && hasNetwork && hasAmount;

  /// Initialize - load providers with instant cached data
  Future<void> init() async {
    try {
      isLoadingProviders = true;
      notifyListeners();

      // Initialize finance data FIRST to ensure balance is loaded
      debugPrint('🏦 Initializing FinanceViewModel...');
      await financeVM.init();

      // Get providers (returns cached data instantly, refreshes in background)
      final providers = await billsService.getAirtimeProviders();
      airtimeProviders.value = providers;

      isLoadingProviders = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing airtime providers: $e');
      isLoadingProviders = false;
      showCustomToast('Failed to load network providers');
      notifyListeners();
    }
  }

  /// Manual refresh for pull-to-refresh
  Future<void> refreshProviders() async {
    try {
      billsService.clearCaches();
      await init();
      showCustomToast('Providers refreshed');
    } catch (e) {
      showCustomToast('Failed to refresh providers');
    }
  }

  // Input setters
  void setPhone(String? p, {bool useController = false, String? providerCode}) {
    // Format phone number to ensure 11 digits with leading zero
    phone = p != null ? formatPhoneNumber(p) : null;
    if (useController && phone != null) {
      phoneNumberController.text = phone!;
    }

    // 🎯 Auto-select provider if provided (for beneficiary selection)
    if (providerCode != null && airtimeProviders.value.isNotEmpty) {
      final matchingProvider = airtimeProviders.value.firstWhere(
        (provider) =>
            provider.code == providerCode ||
            provider.displayName?.toLowerCase() == providerCode.toLowerCase(),
        orElse: () => airtimeProviders.value.first,
      );

      final meta = networkMetas.firstWhere(
        (e) =>
            e.key.toUpperCase() ==
            matchingProvider.displayName?.toUpperCase().trim(),
        orElse: () =>
            NetworkMeta(key: "UNKNOWN", image: "unknown", color: Colors.grey),
      );

      network.value = NetworkProvider(
        name: matchingProvider.name ?? "",
        code: matchingProvider.code ?? "",
        displayName: matchingProvider.displayName ?? "",
        image: meta.image,
      );

      debugPrint(
          '🎯 Auto-selected provider: ${matchingProvider.displayName} for phone: $phone');
    }

    notifyListeners();
  }

  // Helper function to format phone number
  String formatPhoneNumber(dynamic phoneNumber) {
    String phone = phoneNumber.toString();

    // If it's 10 digits, add leading zero
    if (phone.length == 10 && !phone.startsWith('0')) {
      phone = '0$phone';
    }

    return phone;
  }

  void setAmount(String v) {
    amount = num.tryParse(v) ?? 0;
    notifyListeners();
  }

  void setBeneficiaryName(String v) {
    beneficiaryName = v;
    notifyListeners();
  }

  /// Save current form data (called by UI before navigation)
  void save() {
    // Save to BillsRepository for persistence across pages
    bills.beneficiaryName = beneficiaryName;
    bills.saveBeneficiary = saveBeneficiary.value;
    bills.phone = phoneNumberController.text;
    bills.amount = num.tryParse(amountController.text) ?? 0;
    bills.networkProvider = network.value;

    debugPrint(
        '💾 Saved airtime data to repository: Phone=${bills.phone}, Amount=${bills.amount}, Network=${bills.networkProvider?.name}');
  }

  /// Get/restore saved data (called by review page)
  void get() {
    // Restore data from BillsRepository
    beneficiaryName = bills.beneficiaryName;
    saveBeneficiary.value = bills.saveBeneficiary ?? false;
    phone = bills.phone;
    amount = bills.amount ?? 0;
    network.value = bills.networkProvider ??
        NetworkProvider(
          name: "",
          code: "",
          displayName: "",
          image: "unknown",
        );

    // Update controllers
    phoneNumberController.text = phone ?? '';
    amountController.text = amount > 0 ? amount.toString() : '';
    beneficiaryNameController.text = beneficiaryName ?? '';

    debugPrint(
        '📥 Retrieved airtime data from repository: Phone=$phone, Amount=$amount, Network=${network.value?.name}');
    notifyListeners();
  }

  /// Validate balance and return error message if insufficient
  String? validateBalance() {
    final currentBalance = financeVM.walletBalanceNGN.value;

    debugPrint(
        '🔍 REAL-TIME BALANCE CHECK: Amount=$amount, Balance=$currentBalance');

    if (amount > 0 && amount > currentBalance) {
      debugPrint('❌ Real-time balance check FAILED');
      return 'Insufficient balance. Available: NGN ${currentBalance.formatMoney}';
    }
    debugPrint('✅ Real-time balance check PASSED');
    return null;
  }

  /// Validate balance (boolean version)
  Future<bool> hasSufficientBalance() async {
    debugPrint('🔍 BALANCE CHECK STARTED');
    debugPrint('💰 Amount to pay: $amount');
    debugPrint(
        '💳 Current cached balance: ${financeVM.walletBalanceNGN.value}');

    // Refresh balance from API
    await financeVM.getWalletBalance();
    final currentBalance = financeVM.walletBalanceNGN.value;

    debugPrint('💳 Balance after refresh: $currentBalance');
    debugPrint(
        '📊 Comparison: $amount <= $currentBalance = ${amount <= currentBalance}');

    if (amount <= currentBalance) {
      debugPrint('✅ Balance check PASSED');
      return true;
    } else {
      debugPrint('❌ Balance check FAILED');
      debugPrint('💸 Shortfall: ${amount - currentBalance}');
      showCustomToast(
          'Insufficient balance for this transaction. Available: ₦${currentBalance.toStringAsFixed(2)}');
      return false;
    }
  }

  /// Save airtime beneficiary
  Future<void> saveAirtimeBeneficiary() async {
    if (beneficiaryName == null || beneficiaryName!.isEmpty) {
      debugPrint('❌ No beneficiary name provided');
      return;
    }

    try {
      debugPrint('💾 Saving airtime beneficiary: $beneficiaryName for $phone');

      final userId = await getIt<AuthenticationRepository>().getUserId();

      final request = AirtimeAndDataBeneficiary(
        userId: userId,
        name: beneficiaryName,
        provider: network.value?.displayName ??
            network.value?.name, // Use display name instead of code
        phoneNumber: phone,
      );

      final response =
          await beneficiaryApi.saveAirtimeAndDataBeneficiary(request: request);

      if (response.success ?? false) {
        debugPrint('✅ Airtime beneficiary saved successfully');
        showCustomToast("Beneficiary Added", success: true);
      } else {
        debugPrint('❌ Failed to save airtime beneficiary: ${response.message}');
        showCustomToast(response.message ?? 'Failed to save beneficiary');
      }
    } catch (e) {
      debugPrint('❌ Error saving airtime beneficiary: $e');
      showCustomToast('Failed to save beneficiary');
    }
  }

  /// Purchase airtime
  Future<bool> buyAirtime() async {
    // Validation
    if (!isValidInputs) {
      showCustomToast('Please complete all required fields');
      return false;
    }

    if (!await hasSufficientBalance()) {
      return false;
    }

    dropKeyboard();
    startLoader();

    try {
      final userId = await getIt<AuthenticationRepository>().getUserId();
      final selectedNetwork = network.value!;

      final request = AirtimeRequest(
        providerId: selectedNetwork.code,
        amount: amount,
        phoneNumber: phone,
        transactionPin: userService.transactionPin,
        userid: userId,
      );

      final success = await billsService.purchaseAirtime(request);

      if (success) {
        // Refresh wallet balance in background
        financeVM.getWalletBalance();
       

        await navigationService.navigateToReplace(
          Routes.transactionSuccessPageRoute,
          argument: SuccessData(
            amount: 'NGN ${amount.toString()}',
            rawAmount: amount.toString(),
            title: "Airtime Purchase Successful",
            transType: "Airtime Top-up",
            recipient: phone!,
            subTitle:
                "You have successfully purchased NGN $amount airtime on $phone",
          ),
        );
        return true;
      } else {
        showCustomToast('Transaction failed. Please try again.');
        return false;
      }
    } catch (e) {
      debugPrint('Airtime purchase error: $e');
      showCustomToast('Transaction failed. Please try again.');
      return false;
    } finally {
      stopLoader();
    }
  }

  /// Force UI refresh (called by UI when needed)
  void refresh() {
    notifyListeners();
  }

  @override
  void dispose() {
    phoneNumberController.dispose();
    amountController.dispose();
    beneficiaryNameController.dispose();
    network.dispose();
    saveBeneficiary.dispose();
    airtimeProviders.dispose();
    super.dispose();
  }
}
