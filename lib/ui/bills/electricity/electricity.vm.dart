// import 'dart:convert';

// import 'package:flutter/cupertino.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/enum/bills-enum.dart';
// import 'package:mxe_mobile/core/enum/eSchedule.dart';
// import 'package:mxe_mobile/core/model/request/bills-request.dart';
// import 'package:mxe_mobile/core/services/bills-repository.dart';
// import 'package:mxe_mobile/core/services/web-services/bills-services.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
// import 'package:mxe_mobile/ui/profile/schedule-payment/schedule-payment.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/widgets/toast.dart';
// import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

// /// ViewModel for handling electricity bill purchases
// class BuyElectricityViewModel extends BaseViewModel {
//   // Dependencies
//   final BillsRepository _billsRepository = getIt<BillsRepository>();
//   final FinanceViewModel _financeViewModel = getIt<FinanceViewModel>();
//   final BillsApiService _billsApi = getIt<BillsApiService>();

//   // Controllers
//   final TextEditingController phoneNumberController = TextEditingController();
//   final TextEditingController amountController = TextEditingController();

//   // State
//   final ValueNotifier<EScheduleType> scheduleType =
//       ValueNotifier(EScheduleType.month);
//   final ValueNotifier<List<BillService>> electricityProviders =
//       ValueNotifier([]);
//   final ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);
//   final ValueNotifier<bool> schedulePayment = ValueNotifier(false);
//   final ValueNotifier<bool> isVerifyingMeter = ValueNotifier(false);

//   // Form data
//   String? meterNo;
//   String? beneficiaryName;
//   String? customerName;
//   String merchantPlan = 'Prepaid';
//   num amount = 0;
//   ElectricityProviderEnum? selectedVariation; // Legacy support

//   bool _isAutoVerifying = false;
//   bool _isCreatingSchedule = false;

//   // Validation
//   bool get hasAmount => amount > 100;
//   bool get hasMeterNo => meterNo.isNotNullNorEmpty && meterNo!.length >= 8;
//   bool get hasProvider =>
//       selectedVariation?.title != null || selectedProvider.value != null;
//   bool get isFormValid => schedulePayment.value
//       ? hasMeterNo && hasProvider && hasAmount && scheduleType.value != null
//       : hasMeterNo && hasProvider && hasAmount;
//   // bool get isFormValid => schedulePayment.value
//   //     ? hasMeterNo &&
//   //         hasProvider &&
//   //         hasAmount &&
//   //         beneficiaryName.isNotNullNorEmpty
//   //     : hasMeterNo && hasProvider && hasAmount;

//   // ==================== INITIALIZATION ====================

//   Future<void> init() async {
//     await _loadProviders();
//     _loadSavedData();
//   }

//   Future<void> _loadProviders() async {
//     try {
//       final response = await _billsApi.getAllElectricityProviders();

//       if (response.success == true && response.data != null) {
//         final providers = (response.data as List)
//             .map(_parseProvider)
//             .where((provider) => provider != null)
//             .cast<BillService>()
//             .toList();

//         electricityProviders.value = providers;
//         debugPrint('✅ Loaded ${providers.length} electricity providers');
//       } else {
//         _showError(response.message ?? 'Failed to load electricity providers');
//       }
//     } catch (e) {
//       debugPrint('❌ Error loading electricity providers: $e');
//       _showError('Failed to load electricity providers');
//     }
//     notifyListeners();
//   }

//   BillService? _parseProvider(dynamic data) {
//     try {
//       if (data == null || data is! Map<String, dynamic>) return null;

//       final provider = BillService.fromJson(data);
//       return _isValidProvider(provider) ? provider : null;
//     } catch (e) {
//       debugPrint('⚠️ Failed to parse provider: $data - Error: $e');
//       return null;
//     }
//   }

//   bool _isValidProvider(BillService provider) {
//     return provider.name.isNotEmpty &&
//         provider.displayName.isNotEmpty &&
//         provider.code.isNotEmpty;
//   }

//   // ==================== PROVIDER SELECTION ====================

//   void setElectricityVariation(ElectricityProviderEnum variation) {
//     selectedVariation = variation;
//     selectedProvider.value = _findMatchingApiProvider(variation) ??
//         _createFallbackProvider(variation);
//     _resetCustomerData();
//     _autoVerifyIfReady();
//   }

//   void selectProvider(BillService provider) {
//     selectedProvider.value = provider;
//     selectedVariation = _findMatchingLegacyEnum(provider);
//     _resetCustomerData();
//     _autoVerifyIfReady();
//   }

//   BillService? _findMatchingApiProvider(ElectricityProviderEnum variation) {
//     return electricityProviders.value.cast<BillService?>().firstWhere(
//           (provider) => _isProviderMatch(provider, variation),
//           orElse: () => null,
//         );
//   }

//   ElectricityProviderEnum? _findMatchingLegacyEnum(BillService provider) {
//     try {
//       return ElectricityProviderEnum.values.firstWhere(
//         (e) =>
//             e.title?.toLowerCase().contains(
//                 provider.displayName.toLowerCase().split(' ').first) ==
//             true,
//       );
//     } catch (e) {
//       return null;
//     }
//   }

//   bool _isProviderMatch(
//       BillService? provider, ElectricityProviderEnum variation) {
//     if (provider == null || variation.title == null) return false;

//     final legacyTitle = variation.title!.toLowerCase();
//     final apiDisplayName = provider.displayName.toLowerCase();

//     // Exact match
//     if (legacyTitle == apiDisplayName) return true;

//     // Common provider identifiers
//     const providerMatches = {
//       'ibedc': 'ibadan',
//       'ibadan': 'ibadan',
//       'ekedc': 'eko',
//       'eko': 'eko',
//       'ikeja': 'ikeja',
//       'aedc': 'aedc',
//       'abuja': 'abuja',
//     };

//     for (final entry in providerMatches.entries) {
//       if (legacyTitle.contains(entry.key) &&
//           apiDisplayName.contains(entry.value)) {
//         return true;
//       }
//     }

//     return false;
//   }

//   BillService _createFallbackProvider(ElectricityProviderEnum variation) {
//     return BillService(
//       id: variation.title?.replaceAll(' ', '').toLowerCase() ?? '',
//       name: variation.title ?? '',
//       displayName: variation.title ?? '',
//       code: _getProviderCode(variation),
//     );
//   }

//   String _getProviderCode(ElectricityProviderEnum provider) {
//     // Try dynamic mapping first
//     final matchingProvider =
//         electricityProviders.value.cast<BillService?>().firstWhere(
//               (p) =>
//                   p?.displayName.toLowerCase().contains(
//                       provider.title?.toLowerCase().split(' ').first ?? '') ==
//                   true,
//               orElse: () => null,
//             );

//     if (matchingProvider != null) {
//       debugPrint(
//           "🔄 Dynamic mapping: ${provider.title} → ${matchingProvider.code}");
//       return matchingProvider.code;
//     }

//     // Fallback to static mappings
//     const providerCodeMap = {
//       'Ibadan Electricity (IBEDC)': '79261A7B-25AA-46A1-8415-B77665BEA67D',
//       'Eko Electricity (EKEDC)': '8E7485D9-1A67-4205-A49D-691E5B78C20D',
//       'Ikeja Electric': '8F195A43-78B2-491B-A498-0AAB1088BC3F',
//       'AEDC': '13B5041B-7143-46B1-9A88-F355AD7EA1EC',
//       'Enugu Disco': '37D6A210-60DC-4892-B12E-72226E244ABB',
//       'PHED': 'A5B4DACC-0391-4887-A76E-2B0584A8C985',
//       'KEDCO': '51AE44EA-AF4D-401D-ACB5-8CEE818720AA',
//     };

//     final code = providerCodeMap[provider.title] ??
//         provider.title?.replaceAll(' ', '').toUpperCase() ??
//         '';
//     debugPrint("🔄 Fallback mapping: ${provider.title} → $code");
//     return code;
//   }

//   // ==================== FORM MANAGEMENT ====================

//   void setMeterNo(String? value, {bool useController = false}) {
//     final trimmed = value?.trim();
//     if (meterNo != trimmed) {
//       meterNo = trimmed;
//       _resetCustomerData();

//       if (useController && meterNo != null) {
//         phoneNumberController.text = meterNo!;
//       }
//       _autoVerifyIfReady();
//     }
//   }

//   void setAmount(String value) {
//     final newAmount = num.tryParse(value) ?? 0;
//     if (amount != newAmount) {
//       amount = newAmount;
//       if (amountController.text != value) {
//         amountController.text = value;
//       }
//       _autoVerifyIfReady();
//     }
//   }

//   void setMerchantPlan(String plan) {
//     if (merchantPlan != plan) {
//       merchantPlan = plan;
//       _resetCustomerData();
//       _autoVerifyIfReady();
//     }
//   }

//   void setBeneficiaryName(String value) {
//     final trimmed = value.trim();
//     if (beneficiaryName != trimmed) {
//       beneficiaryName = trimmed;
//       notifyListeners();
//     }
//   }

//   void setElectricitySchedule(EScheduleType type) {
//     if (scheduleType.value != type) {
//       scheduleType.value = type;
//       notifyListeners();
//     }
//   }

//   void _resetCustomerData() {
//     customerName = null;
//     notifyListeners();
//   }

//   // ==================== AUTO-VERIFICATION ====================

//   void _autoVerifyIfReady() {
//     if (hasMeterNo &&
//         hasProvider &&
//         hasAmount &&
//         !isVerifyingMeter.value &&
//         !_isAutoVerifying) {
//       _isAutoVerifying = true;
//       Future.delayed(const Duration(milliseconds: 800), () {
//         if (hasMeterNo && hasProvider && hasAmount && !isVerifyingMeter.value) {
//           verifyMeter(isAutoVerification: true);
//         }
//         _isAutoVerifying = false;
//       });
//     }
//   }

//   // ==================== METER VERIFICATION ====================

//   Future<bool> verifyMeter({bool isAutoVerification = false}) async {
//     if (!_canVerifyMeter()) return false;

//     isVerifyingMeter.value = true;
//     notifyListeners();

//     try {
//       final response = await _billsApi.verifyElectricityMeter(
//         meterNumber: meterNo!,
//         providerId: _getSelectedProviderId(),
//         amount: amount.toString(),
//         merchantPlan: merchantPlan,
//       );

//       if (response.success == true) {
//         customerName = _extractCustomerName(response.data);

//         if (!isAutoVerification) {
//           final message =
//               'Meter verified successfully${customerName != null ? ' for $customerName' : ''}';
//           _showSuccess(message);
//         }

//         return true;
//       } else {
//         customerName = null;
//         _showError(response.message ?? 'Meter verification failed');
//         return false;
//       }
//     } catch (e) {
//       customerName = null;
//       _showError(_formatVerificationError(e));
//       return false;
//     } finally {
//       isVerifyingMeter.value = false;
//       notifyListeners();
//     }
//   }

//   bool _canVerifyMeter() {
//     if (!hasMeterNo || !hasProvider || amount <= 0) {
//       _showError(
//           'Please enter meter number, select provider, and enter amount');
//       return false;
//     }
//     return true;
//   }

//   String _getSelectedProviderId() {
//     if (selectedProvider.value != null) {
//       return selectedProvider.value!.code;
//     } else if (selectedVariation != null) {
//       return _getProviderCode(selectedVariation!);
//     } else {
//       throw Exception('No provider selected');
//     }
//   }

//   String? _extractCustomerName(dynamic data) {
//     if (data == null) return null;

//     final dataMap = data as Map<String, dynamic>?;
//     return dataMap?['customerName'] ??
//         dataMap?['customer_name'] ??
//         dataMap?['name'] ??
//         dataMap?['customerInfo']?['name'];
//   }

//   String _formatVerificationError(dynamic error) {
//     final errorMessage = error.toString();

//     if (errorMessage.contains('Could not find meter details')) {
//       return 'Invalid meter number or provider combination';
//     } else if (errorMessage.contains('Bad Gateway')) {
//       return 'Service temporarily unavailable. Please try again.';
//     }

//     return errorMessage;
//   }

//   // ==================== PURCHASE FLOW ====================

//   Future<bool> purchaseElectricity() async {
//     if (!_canPurchase()) return false;

//     final balanceError = await _validateBalance();
//     if (balanceError != null) {
//       _showError(balanceError);
//       return false;
//     }

//     return await _executePurchase();
//   }

//   bool _canPurchase() {
//     if (isLoading || isVerifyingMeter.value) return false;

//     if (!isFormValid) {
//       _showError('Please complete all required fields');
//       return false;
//     }

//     return true;
//   }

//   Future<String?> _validateBalance() async {
//     await _financeViewModel.getWalletBalance();
//     final balance = _financeViewModel.getAvailableBalance();
//     return amount <= balance ? null : 'Insufficient balance';
//   }

//   Future<bool> _executePurchase() async {
//     startLoader();

//     try {
//       final success = await _submitPurchase();

//       if (success) {
//         await _financeViewModel.getWalletBalance();

//         if (schedulePayment.value && !_isCreatingSchedule) {
//           await _createScheduledPaymentSafely();
//         }

//         await _navigateToSuccess();
//         _saveDataInBackground();
//       }

//       return success;
//     } catch (e) {
//       _showError(_formatPurchaseError(e));
//       return false;
//     } finally {
//       stopLoader();
//     }
//   }

//   Future<bool> _submitPurchase() async {
//     final userId = userService.userCredentials.value.id;
//     final transactionPin = userService.transactionPin;

//     if (userId?.isEmpty != false) {
//       throw Exception('User authentication failed');
//     }

//     if (transactionPin?.isEmpty != false) {
//       throw Exception('Transaction PIN not set');
//     }

//     final request = ElectricityPurchaseRequest(
//       providerId: _getSelectedProviderId(),
//       meterNumber: meterNo!,
//       amount: amount,
//       merchantPlan: merchantPlan,
//       transactionPin: transactionPin!,
//       userid: userId!,
//     );

//     final response = await _billsApi.purchaseElectricity(request);

//     if (response.success == true) {
//       return true;
//     } else {
//       throw Exception(response.message ?? 'Electricity purchase failed');
//     }
//   }

//   String _formatPurchaseError(dynamic error) {
//     String message = error.toString();
//     if (message.startsWith('Exception: ')) {
//       message = message.substring(11);
//     }
//     return message;
//   }

//   Future<void> _navigateToSuccess() async {
//     final providerName = selectedProvider.value?.displayName ??
//         selectedVariation?.title ??
//         'Provider';
//     final customerInfo = customerName != null ? ' for $customerName' : '';

//     final successData = SuccessData(
//       amount: amount.toString(),
//       title: 'Electricity Payment Successful',
//       transType: 'Electricity Bill',
//       recipient: meterNo!,
//       subTitle:
//           'You have successfully paid ₦$amount to $providerName for meter $meterNo$customerInfo',
//     );

//     await navigationService.navigateToReplace(
//       Routes.transactionSuccessPageRoute,
//       argument: successData,
//     );
//   }

//   Future<void> _createScheduledPaymentSafely() async {
//     if (_isCreatingSchedule) {
//       debugPrint("⚠️ Schedule creation already in progress, skipping...");
//       return;
//     }

//     _isCreatingSchedule = true;

//     try {
//       debugPrint("🔄 Creating scheduled electricity payment...");

//       final scheduleVM = getIt<SchedulePaymentViewModel>();
//       final userId = userService.userCredentials.value.id;

//       if (userId?.isEmpty == true) {
//         throw Exception("User ID is missing");
//       }

//       if (amount <= 0) {
//         throw Exception("Amount is missing");
//       }

//       final scheduleData = {
//         "userId": userId!,
//         "amount": amount,
//         "runningStatus": true,
//         "paymentType": "Electricity",
//         "duration": _getProperDurationEnum(scheduleType.value),
//         "provider": _getProperElectricityProviderEnum(
//             selectedProvider.value?.displayName ??
//                 selectedVariation?.title ??
//                 ""),
//         "deviceNumber": meterNo!,
//         "deviceType": "meter",
//         "phoneNumber": userService.userCredentials.value.phoneNumber ?? "",
//         "product_id": merchantPlan,
//       };

//       debugPrint("📤 Electricity schedule data: ${jsonEncode(scheduleData)}");

//       final result = await scheduleVM.createSchedule(scheduleData);

//       if (result) {
//         debugPrint("✅ Electricity schedule created successfully");
//         showCustomToast("Auto-payment scheduled successfully!", success: true);
//       } else {
//         debugPrint("⚠️ Electricity schedule creation failed");
//         showCustomToast("Payment successful, but auto-scheduling failed",
//             isWarning: true);
//       }
//     } catch (e) {
//       debugPrint("❌ Exception in createSchedulePayment: $e");
//       showCustomToast("Payment successful, but auto-scheduling failed",
//           isWarning: true);
//     } finally {
//       _isCreatingSchedule = false;
//     }
//   }

//   String _getProperDurationEnum(EScheduleType? scheduleType) {
//     switch (scheduleType) {
//       case EScheduleType.week:
//         return "Every Week";
//       case EScheduleType.month:
//         return "Every Month";
//       case null:
//         return "Every Month";
//     }
//   }

//   String _getProperElectricityProviderEnum(String providerName) {
//     switch (providerName.toUpperCase()) {
//       case 'IKEJA ELECTRIC':
//       case 'IKEDC':
//         return "IKEDC";
//       case 'EKO ELECTRICITY':
//       case 'EKEDC':
//         return "EKEDC";
//       case 'IBADAN ELECTRICITY':
//       case 'IBEDC':
//         return "IBEDC";
//       case 'AEDC':
//         return "AEDC";
//       case 'PHED':
//         return "PHED";
//       case 'KEDCO':
//         return "KEDCO";
//       default:
//         return providerName.toUpperCase();
//     }
//   }

//   // ==================== DATA PERSISTENCE ====================

//   void _saveDataInBackground() {
//     _saveBeneficiaryIfNeeded().catchError((error) {
//       debugPrint('Failed to save beneficiary: $error');
//     });

//     save();
//   }

//   Future<void> _saveBeneficiaryIfNeeded() async {
//     if (schedulePayment.value && beneficiaryName?.isNotEmpty == true) {
//       debugPrint('Saving beneficiary: $beneficiaryName');
//       // TODO: Implement beneficiary save API call
//     }
//   }

//   void save() {
//     _billsRepository.meterNo = meterNo;
//     _billsRepository.schedulePayment = schedulePayment.value;
//     _billsRepository.amount = amount;
//     _billsRepository.beneficiaryName = beneficiaryName;
//     _billsRepository.selectedElectricityProvider = selectedProvider.value;
//     _billsRepository.electricityProviderEnum = selectedVariation;
//     _billsRepository.scheduleType =
//         schedulePayment.value ? scheduleType.value : null;
//   }

//   void _loadSavedData() {
//     meterNo = _billsRepository.meterNo;
//     schedulePayment.value = _billsRepository.schedulePayment ?? false;
//     amount = _billsRepository.amount;
//     beneficiaryName = _billsRepository.beneficiaryName;
//     selectedProvider.value = _billsRepository.selectedElectricityProvider;
//     selectedVariation = _billsRepository.electricityProviderEnum;
//     // scheduleType.value = _billsRepository.scheduleType ?? EScheduleType.month;
//     scheduleType.value = _billsRepository.scheduleType!;

//     _updateControllers();
//     notifyListeners();
//   }

//   void _updateControllers() {
//     if (meterNo != null) {
//       phoneNumberController.text = meterNo!;
//     }
//     if (amount > 0) {
//       amountController.text = amount.toString();
//     }
//   }

//   // ==================== UTILITY METHODS ====================

//   void _showError(String message) => showCustomToast(message);
//   void _showSuccess(String message) => showCustomToast(message);

//   void clearForm() {
//     meterNo = null;
//     beneficiaryName = null;
//     customerName = null;
//     amount = 0;
//     selectedProvider.value = null;
//     selectedVariation = null;
//     schedulePayment.value = false;

//     phoneNumberController.clear();
//     amountController.clear();

//     notifyListeners();
//   }

//   // Legacy method support
//   void get() => _loadSavedData();
//   void refresh() => notifyListeners();

//   @override
//   void dispose() {
//     _isCreatingSchedule = false;
//     phoneNumberController.dispose();
//     amountController.dispose();
//     scheduleType.dispose();
//     electricityProviders.dispose();
//     selectedProvider.dispose();
//     schedulePayment.dispose();
//     isVerifyingMeter.dispose();
//     super.dispose();
//   }
// }

// import 'dart:convert';

// import 'package:flutter/cupertino.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/enum/bills-enum.dart';
// import 'package:mxe_mobile/core/enum/eSchedule.dart';
// import 'package:mxe_mobile/core/model/request/bills-request.dart';
// import 'package:mxe_mobile/core/services/bills-repository.dart';
// import 'package:mxe_mobile/core/services/web-services/bills-services.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
// import 'package:mxe_mobile/ui/profile/schedule-payment/schedule-payment.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/widgets/toast.dart';
// import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

// /// ViewModel for handling electricity bill purchases
// class BuyElectricityViewModel extends BaseViewModel {
//   // Dependencies
//   final BillsRepository _billsRepository = getIt<BillsRepository>();
//   final FinanceViewModel _financeViewModel = getIt<FinanceViewModel>();
//   final BillsApiService _billsApi = getIt<BillsApiService>();

//   // Controllers
//   final TextEditingController phoneNumberController = TextEditingController();
//   final TextEditingController amountController = TextEditingController();

//   // State
//   final ValueNotifier<EScheduleType> scheduleType =
//       ValueNotifier(EScheduleType.month);
//   final ValueNotifier<List<BillService>> electricityProviders =
//       ValueNotifier([]);
//   final ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);
//   final ValueNotifier<bool> schedulePayment = ValueNotifier(false);
//   final ValueNotifier<bool> isVerifyingMeter = ValueNotifier(false);

//   // Form data
//   String? meterNo;
//   String? beneficiaryName;
//   String? customerName;
//   String merchantPlan = 'Prepaid';
//   num amount = 0;
//   String? merchantToken; // Add this to store the token
//   ElectricityProviderEnum? selectedVariation; // Legacy support

//   bool _isAutoVerifying = false;
//   bool _isCreatingSchedule = false;

//   // Validation
//   bool get hasAmount => amount > 100;
//   bool get hasMeterNo => meterNo.isNotNullNorEmpty && meterNo!.length >= 8;
//   bool get hasProvider =>
//       selectedVariation?.title != null || selectedProvider.value != null;

//   bool get isFormValid => schedulePayment.value
//       ? hasMeterNo && hasProvider && hasAmount && scheduleType.value != null
//       : hasMeterNo && hasProvider && hasAmount;

//   // ==================== INITIALIZATION ====================

//   Future<void> init() async {
//     await _loadProviders();
//     _loadSavedData();
//   }

//   Future<void> _loadProviders() async {
//     try {
//       final response = await _billsApi.getAllElectricityProviders();

//       if (response.success == true && response.data != null) {
//         final providers = (response.data as List)
//             .map(_parseProvider)
//             .where((provider) => provider != null)
//             .cast<BillService>()
//             .toList();

//         electricityProviders.value = providers;
//         debugPrint('✅ Loaded ${providers.length} electricity providers');
//       } else {
//         _showError(response.message ?? 'Failed to load electricity providers');
//       }
//     } catch (e) {
//       debugPrint('❌ Error loading electricity providers: $e');
//       _showError('Failed to load electricity providers');
//     }
//     notifyListeners();
//   }

//   BillService? _parseProvider(dynamic data) {
//     try {
//       if (data == null || data is! Map<String, dynamic>) return null;

//       final provider = BillService.fromJson(data);
//       return _isValidProvider(provider) ? provider : null;
//     } catch (e) {
//       debugPrint('⚠️ Failed to parse provider: $data - Error: $e');
//       return null;
//     }
//   }

//   bool _isValidProvider(BillService provider) {
//     return provider.name.isNotEmpty &&
//         provider.displayName.isNotEmpty &&
//         provider.code.isNotEmpty;
//   }

//   // ==================== PROVIDER SELECTION ====================

//   void setElectricityVariation(ElectricityProviderEnum variation) {
//     selectedVariation = variation;
//     selectedProvider.value = _findMatchingApiProvider(variation) ??
//         _createFallbackProvider(variation);
//     _resetCustomerData();
//     _autoVerifyIfReady();
//   }

//   void selectProvider(BillService provider) {
//     selectedProvider.value = provider;
//     selectedVariation = _findMatchingLegacyEnum(provider);
//     _resetCustomerData();
//     _autoVerifyIfReady();
//   }

//   BillService? _findMatchingApiProvider(ElectricityProviderEnum variation) {
//     return electricityProviders.value.cast<BillService?>().firstWhere(
//           (provider) => _isProviderMatch(provider, variation),
//           orElse: () => null,
//         );
//   }

//   ElectricityProviderEnum? _findMatchingLegacyEnum(BillService provider) {
//     try {
//       return ElectricityProviderEnum.values.firstWhere(
//         (e) =>
//             e.title?.toLowerCase().contains(
//                 provider.displayName.toLowerCase().split(' ').first) ==
//             true,
//       );
//     } catch (e) {
//       return null;
//     }
//   }

//   bool _isProviderMatch(
//       BillService? provider, ElectricityProviderEnum variation) {
//     if (provider == null || variation.title == null) return false;

//     final legacyTitle = variation.title!.toLowerCase();
//     final apiDisplayName = provider.displayName.toLowerCase();

//     // Exact match
//     if (legacyTitle == apiDisplayName) return true;

//     // Common provider identifiers
//     const providerMatches = {
//       'ibedc': 'ibadan',
//       'ibadan': 'ibadan',
//       'ekedc': 'eko',
//       'eko': 'eko',
//       'ikeja': 'ikeja',
//       'aedc': 'aedc',
//       'abuja': 'abuja',
//     };

//     for (final entry in providerMatches.entries) {
//       if (legacyTitle.contains(entry.key) &&
//           apiDisplayName.contains(entry.value)) {
//         return true;
//       }
//     }

//     return false;
//   }

//   BillService _createFallbackProvider(ElectricityProviderEnum variation) {
//     return BillService(
//       id: variation.title?.replaceAll(' ', '').toLowerCase() ?? '',
//       name: variation.title ?? '',
//       displayName: variation.title ?? '',
//       code: _getProviderCode(variation),
//     );
//   }

//   String _getProviderCode(ElectricityProviderEnum provider) {
//     // Try dynamic mapping first
//     final matchingProvider =
//         electricityProviders.value.cast<BillService?>().firstWhere(
//               (p) =>
//                   p?.displayName.toLowerCase().contains(
//                       provider.title?.toLowerCase().split(' ').first ?? '') ==
//                   true,
//               orElse: () => null,
//             );

//     if (matchingProvider != null) {
//       debugPrint(
//           "🔄 Dynamic mapping: ${provider.title} → ${matchingProvider.code}");
//       return matchingProvider.code;
//     }

//     // Fallback to static mappings
//     const providerCodeMap = {
//       'Ibadan Electricity (IBEDC)': '79261A7B-25AA-46A1-8415-B77665BEA67D',
//       'Eko Electricity (EKEDC)': '8E7485D9-1A67-4205-A49D-691E5B78C20D',
//       'Ikeja Electric': '8F195A43-78B2-491B-A498-0AAB1088BC3F',
//       'AEDC': '13B5041B-7143-46B1-9A88-F355AD7EA1EC',
//       'Enugu Disco': '37D6A210-60DC-4892-B12E-72226E244ABB',
//       'PHED': 'A5B4DACC-0391-4887-A76E-2B0584A8C985',
//       'KEDCO': '51AE44EA-AF4D-401D-ACB5-8CEE818720AA',
//     };

//     final code = providerCodeMap[provider.title] ??
//         provider.title?.replaceAll(' ', '').toUpperCase() ??
//         '';
//     debugPrint("🔄 Fallback mapping: ${provider.title} → $code");
//     return code;
//   }

//   // ==================== FORM MANAGEMENT ====================

//   void setMeterNo(String? value, {bool useController = false}) {
//     final trimmed = value?.trim();
//     if (meterNo != trimmed) {
//       meterNo = trimmed;
//       _resetCustomerData();

//       if (useController && meterNo != null) {
//         phoneNumberController.text = meterNo!;
//       }
//       _autoVerifyIfReady();
//     }
//   }

//   void setAmount(String value) {
//     final newAmount = num.tryParse(value) ?? 0;
//     if (amount != newAmount) {
//       amount = newAmount;
//       if (amountController.text != value) {
//         amountController.text = value;
//       }
//       _autoVerifyIfReady();
//     }
//   }

//   void setMerchantPlan(String plan) {
//     if (merchantPlan != plan) {
//       merchantPlan = plan;
//       _resetCustomerData();
//       _autoVerifyIfReady();
//     }
//   }

//   void setBeneficiaryName(String value) {
//     final trimmed = value.trim();
//     if (beneficiaryName != trimmed) {
//       beneficiaryName = trimmed;
//       notifyListeners();
//     }
//   }

//   void setElectricitySchedule(EScheduleType type) {
//     if (scheduleType.value != type) {
//       scheduleType.value = type;
//       notifyListeners();
//     }
//   }

//   void _resetCustomerData() {
//     customerName = null;
//     notifyListeners();
//   }

//   // ==================== AUTO-VERIFICATION ====================

//   void _autoVerifyIfReady() {
//     if (hasMeterNo &&
//         hasProvider &&
//         hasAmount &&
//         !isVerifyingMeter.value &&
//         !_isAutoVerifying) {
//       _isAutoVerifying = true;
//       Future.delayed(const Duration(milliseconds: 800), () {
//         if (hasMeterNo && hasProvider && hasAmount && !isVerifyingMeter.value) {
//           verifyMeter(isAutoVerification: true);
//         }
//         _isAutoVerifying = false;
//       });
//     }
//   }

//   // ==================== METER VERIFICATION ====================

//   Future<bool> verifyMeter({bool isAutoVerification = false}) async {
//     if (!_canVerifyMeter()) return false;

//     isVerifyingMeter.value = true;
//     notifyListeners();

//     try {
//       final response = await _billsApi.verifyElectricityMeter(
//         meterNumber: meterNo!,
//         providerId: _getSelectedProviderId(),
//         amount: amount.toString(),
//         merchantPlan: merchantPlan,
//       );

//       if (response.success == true) {
//         customerName = _extractCustomerName(response.data);

//         if (!isAutoVerification) {
//           final message =
//               'Meter verified successfully${customerName != null ? ' for $customerName' : ''}';
//           _showSuccess(message);
//         }

//         return true;
//       } else {
//         customerName = null;
//         _showError(response.message ?? 'Meter verification failed');
//         return false;
//       }
//     } catch (e) {
//       customerName = null;
//       _showError(_formatVerificationError(e));
//       return false;
//     } finally {
//       isVerifyingMeter.value = false;
//       notifyListeners();
//     }
//   }

//   bool _canVerifyMeter() {
//     if (!hasMeterNo || !hasProvider || amount <= 0) {
//       _showError(
//           'Please enter meter number, select provider, and enter amount');
//       return false;
//     }
//     return true;
//   }

//   String _getSelectedProviderId() {
//     if (selectedProvider.value != null) {
//       return selectedProvider.value!.code;
//     } else if (selectedVariation != null) {
//       return _getProviderCode(selectedVariation!);
//     } else {
//       throw Exception('No provider selected');
//     }
//   }

//   String? _extractCustomerName(dynamic data) {
//     if (data == null) return null;

//     final dataMap = data as Map<String, dynamic>?;
//     return dataMap?['customerName'] ??
//         dataMap?['customer_name'] ??
//         dataMap?['name'] ??
//         dataMap?['customerInfo']?['name'];
//   }

//   String _formatVerificationError(dynamic error) {
//     final errorMessage = error.toString();

//     if (errorMessage.contains('Could not find meter details')) {
//       return 'Invalid meter number or provider combination';
//     } else if (errorMessage.contains('Bad Gateway')) {
//       return 'Service temporarily unavailable. Please try again.';
//     }

//     return errorMessage;
//   }

//   // ==================== PURCHASE FLOW ====================

//   Future<bool> purchaseElectricity() async {
//     if (!_canPurchase()) return false;

//     final balanceError = await _validateBalance();
//     if (balanceError != null) {
//       _showError(balanceError);
//       return false;
//     }

//     return await _executePurchase();
//   }

//   bool _canPurchase() {
//     if (isLoading || isVerifyingMeter.value) return false;

//     if (!isFormValid) {
//       _showError('Please complete all required fields');
//       return false;
//     }

//     return true;
//   }

//   Future<String?> _validateBalance() async {
//     await _financeViewModel.getWalletBalance();
//     final balance = _financeViewModel.getAvailableBalance();
//     return amount <= balance ? null : 'Insufficient balance';
//   }

//   Future<bool> _executePurchase() async {
//     startLoader();

//     try {
//       final success = await _submitPurchase();

//       if (success) {
//         await _financeViewModel.getWalletBalance();

//         if (schedulePayment.value && !_isCreatingSchedule) {
//           await _createScheduledPaymentSafely();
//         }

//         await _navigateToSuccess();
//         _saveDataInBackground();
//       }

//       return success;
//     } catch (e) {
//       _showError(_formatPurchaseError(e));
//       return false;
//     } finally {
//       stopLoader();
//     }
//   }

//   Future<bool> _submitPurchase() async {
//     final userId = userService.userCredentials.value.id;
//     final transactionPin = userService.transactionPin;

//     if (userId?.isEmpty != false) {
//       throw Exception('User authentication failed');
//     }

//     if (transactionPin?.isEmpty != false) {
//       throw Exception('Transaction PIN not set');
//     }

//     final request = ElectricityPurchaseRequest(
//       providerId: _getSelectedProviderId(),
//       meterNumber: meterNo!,
//       amount: amount,
//       merchantPlan: merchantPlan,
//       transactionPin: transactionPin!,
//       userid: userId!,
//     );

//     final response = await _billsApi.purchaseElectricity(request);

//     if (response.success == true) {
//       // Extract merchant token from response
//       merchantToken = _extractMerchantToken(response.message);
//       return true;
//     } else {
//       throw Exception(response.message ?? 'Electricity purchase failed');
//     }
//   }

//   String _formatPurchaseError(dynamic error) {
//     String message = error.toString();
//     if (message.startsWith('Exception: ')) {
//       message = message.substring(11);
//     }
//     return message;
//   }

//   Future<void> _navigateToSuccess() async {
//     final providerName = selectedProvider.value?.displayName ??
//         selectedVariation?.title ??
//         'Provider';
//     final customerInfo = customerName != null ? ' for $customerName' : '';

//     final successData = SuccessData(
//       // amount: amount.toString(),
//       amount: "₦${amount.toString()}", // Formatted amount for display
//       rawAmount: amount.toString(), // ← Add this line
//       title: 'Electricity Payment Successful',
//       transType: 'Electricity Bill',
//       recipient: meterNo!,
//       token: merchantToken, // Add the merchant token
//       subTitle:
//           'You have successfully paid ₦$amount to $providerName for meter $meterNo$customerInfo',
//     );

//     await navigationService.navigateToReplace(
//       Routes.transactionSuccessPageRoute,
//       argument: successData,
//     );
//   }

//   String? _extractMerchantToken(String? message) {
//     if (message == null) return null;

//     // Extract token from message like: "token: 17418177941517048261"
//     final tokenRegex = RegExp(r'token:\s*(\d+)');
//     final match = tokenRegex.firstMatch(message);

//     return match?.group(1);
//   }

//   Future<void> _createScheduledPaymentSafely() async {
//     if (_isCreatingSchedule) {
//       debugPrint("⚠️ Schedule creation already in progress, skipping...");
//       return;
//     }

//     _isCreatingSchedule = true;

//     try {
//       debugPrint("🔄 Creating scheduled electricity payment...");

//       final scheduleVM = getIt<SchedulePaymentViewModel>();
//       final userId = userService.userCredentials.value.id;

//       if (userId?.isEmpty == true) {
//         throw Exception("User ID is missing");
//       }

//       if (amount <= 0) {
//         throw Exception("Amount is missing");
//       }

//       // Fix the payload to match what backend expects
//       final scheduleData = {
//         "userId": userId!,
//         "amount": amount.toInt(), // Convert to int
//         "runningStatus": true,
//         "paymentType": "Electricity", // Make sure this matches backend enum
//         "duration": _getProperDurationEnum(scheduleType.value),
//         "provider": _getProperElectricityProviderEnum(
//             selectedProvider.value?.displayName ??
//                 selectedVariation?.title ??
//                 ""),
//         "deviceNumber": meterNo!,
//         "deviceType": "meter",
//         "phoneNumber": userService.userCredentials.value.phoneNumber ?? "",
//         "product_id":
//             _getSelectedProviderId(), // Use provider ID instead of merchantPlan
//       };

//       debugPrint("📤 Electricity schedule data: ${jsonEncode(scheduleData)}");

//       final result = await scheduleVM.createSchedule(scheduleData);

//       if (result) {
//         debugPrint("✅ Electricity schedule created successfully");
//         showCustomToast("Auto-payment scheduled successfully!");
//       } else {
//         debugPrint("⚠️ Electricity schedule creation failed");
//         showCustomToast("Payment successful, but auto-scheduling failed");
//       }
//     } catch (e) {
//       debugPrint("❌ Exception in createSchedulePayment: $e");
//       showCustomToast("Payment successful, but auto-scheduling failed");
//     } finally {
//       _isCreatingSchedule = false;
//     }
//   }

//   String _getProperDurationEnum(EScheduleType? scheduleType) {
//     switch (scheduleType) {
//       case EScheduleType.week:
//         return "Every Week";
//       case EScheduleType.month:
//         return "Every Month";
//       case null:
//         return "Every Month";
//     }
//   }

//   String _getProperElectricityProviderEnum(String providerName) {
//     // Normalize the provider name to match backend expectations
//     final normalizedName = providerName.toUpperCase().trim();

//     switch (normalizedName) {
//       case 'IKEJA ELECTRIC':
//       case 'IKEJA ELECTRICITY (IKEDC)':
//       case 'IKEDC':
//         return "IKEDC";
//       case 'EKO ELECTRICITY':
//       case 'EKO ELECTRICITY (EKEDC)':
//       case 'EKEDC':
//         return "EKEDC";
//       case 'IBADAN ELECTRICITY':
//       case 'IBADAN ELECTRICITY (IBEDC)':
//       case 'IBADAN DISCO':
//       case 'IBEDC':
//         return "IBEDC";
//       case 'AEDC':
//       case 'ABUJA ELECTRICITY':
//         return "AEDC";
//       case 'PHED':
//       case 'PORT HARCOURT ELECTRICITY':
//         return "PHED";
//       case 'KEDCO':
//       case 'KANO ELECTRICITY':
//         return "KEDCO";
//       case 'ENUGU DISCO':
//       case 'ENUGU ELECTRICITY':
//         return "EEDC"; // Fix: backend might expect EEDC instead of ENUGU DISCO
//       case 'JOS ELECTRICITY':
//       case 'JED':
//         return "JED";
//       case 'KADUNA ELECTRIC':
//         return "KAEDCO";
//       case 'YOLA ELECTRICITY':
//       case 'YEDC':
//         return "YEDC";
//       default:
//         // Fallback to the original name
//         return normalizedName;
//     }
//   }

//   // ==================== DATA PERSISTENCE ====================

//   void _saveDataInBackground() {
//     _saveBeneficiaryIfNeeded().catchError((error) {
//       debugPrint('Failed to save beneficiary: $error');
//     });

//     save();
//   }

//   Future<void> _saveBeneficiaryIfNeeded() async {
//     if (schedulePayment.value && beneficiaryName?.isNotEmpty == true) {
//       debugPrint('Saving beneficiary: $beneficiaryName');
//       // TODO: Implement beneficiary save API call
//     }
//   }

//   void save() {
//     _billsRepository.meterNo = meterNo;
//     _billsRepository.schedulePayment = schedulePayment.value;
//     _billsRepository.amount = amount;
//     _billsRepository.beneficiaryName = beneficiaryName;
//     _billsRepository.selectedElectricityProvider = selectedProvider.value;
//     _billsRepository.electricityProviderEnum = selectedVariation;
//     _billsRepository.scheduleType =
//         schedulePayment.value ? scheduleType.value : null;
//   }

//   void _loadSavedData() {
//     meterNo = _billsRepository.meterNo;
//     schedulePayment.value = _billsRepository.schedulePayment ?? false;
//     amount = _billsRepository.amount;
//     beneficiaryName = _billsRepository.beneficiaryName;
//     selectedProvider.value = _billsRepository.selectedElectricityProvider;
//     selectedVariation = _billsRepository.electricityProviderEnum;
//     scheduleType.value = _billsRepository.scheduleType ?? EScheduleType.month;

//     _updateControllers();
//     notifyListeners();
//   }

//   void _updateControllers() {
//     if (meterNo != null) {
//       phoneNumberController.text = meterNo!;
//     }
//     if (amount > 0) {
//       amountController.text = amount.toString();
//     }
//   }

//   // ==================== UTILITY METHODS ====================

//   void _showError(String message) => showCustomToast(message);
//   void _showSuccess(String message) => showCustomToast(message);

//   void clearForm() {
//     meterNo = null;
//     beneficiaryName = null;
//     customerName = null;
//     amount = 0;
//     selectedProvider.value = null;
//     selectedVariation = null;
//     schedulePayment.value = false;

//     phoneNumberController.clear();
//     amountController.clear();

//     notifyListeners();
//   }

//   // Legacy method support
//   void get() => _loadSavedData();
//   void refresh() => notifyListeners();

//   @override
//   void dispose() {
//     _isCreatingSchedule = false;
//     phoneNumberController.dispose();
//     amountController.dispose();
//     scheduleType.dispose();
//     electricityProviders.dispose();
//     selectedProvider.dispose();
//     schedulePayment.dispose();
//     isVerifyingMeter.dispose();
//     super.dispose();
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/enum/bills-enum.dart';
// import 'package:mxe_mobile/core/enum/eSchedule.dart';
// import 'package:mxe_mobile/core/model/request/bills-request.dart';
// import 'package:mxe_mobile/core/services/auth-repository.dart';
// import 'package:mxe_mobile/core/services/web-services/bill-services.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/widgets/toast.dart';
// import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

// /// Simplified Electricity ViewModel - UI state only, data handled by BillsService
// class BuyElectricityViewModel extends BaseViewModel {
//   final BillsService billsService = BillsService();
//   final FinanceViewModel financeVM = getIt<FinanceViewModel>();

//   // Controllers
//   final TextEditingController phoneNumberController = TextEditingController();
//   final TextEditingController amountController = TextEditingController();

//   // UI State
//   String? meterNo;
//   String? beneficiaryName;
//   String? customerName; // Verified customer name
//   String merchantPlan = 'Prepaid';
//   num amount = 0;
//   String? merchantToken; // Token from successful purchase

//   // Schedule payment state
//   final ValueNotifier<EScheduleType> scheduleType = ValueNotifier(EScheduleType.month);
//   final ValueNotifier<bool> schedulePayment = ValueNotifier(false);

//   // Providers state
//   final ValueNotifier<List<BillService>> electricityProviders = ValueNotifier([]);
//   final ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);
//   final ValueNotifier<bool> isVerifyingMeter = ValueNotifier(false);

//   // Legacy enum support (for existing UI)
//   ElectricityProviderEnum? selectedVariation;

//   // Validation
//   bool get hasAmount => amount > 100;
//   bool get hasMeterNo => meterNo.isNotNullNorEmpty && meterNo!.length >= 8;
//   bool get hasProvider => selectedVariation != null || selectedProvider.value != null;

//   bool get isFormValid => schedulePayment.value
//       ? hasMeterNo && hasProvider && hasAmount && scheduleType.value != null
//       : hasMeterNo && hasProvider && hasAmount;

//   /// Initialize - load electricity providers
//   Future<void> init() async {
//     try {
//       final providers = await billsService.getElectricityProviders();
//       electricityProviders.value = providers;
//       notifyListeners();
//     } catch (e) {
//       debugPrint('Error loading electricity providers: $e');
//       showCustomToast('Failed to load electricity providers');
//     }
//   }

//   /// Select provider using existing enum (for UI compatibility)
//   void setElectricityVariation(ElectricityProviderEnum variation) {
//     selectedVariation = variation;

//     // Try to find matching API provider
//     selectedProvider.value = billsService.getElectricityProviderByEnum(variation);

//     customerName = null; // Reset verification
//     notifyListeners();

//     // Auto-verify if ready
//     if (hasMeterNo && hasProvider && hasAmount) {
//       verifyMeter(isAutoVerification: true);
//     }
//   }

//   /// Select provider directly (if using provider list)
//   void selectProvider(BillService provider) {
//     selectedProvider.value = provider;

//     // Try to find matching enum
//     selectedVariation = _findMatchingEnum(provider);

//     customerName = null; // Reset verification
//     notifyListeners();

//     // Auto-verify if ready
//     if (hasMeterNo && hasProvider && hasAmount) {
//       verifyMeter(isAutoVerification: true);
//     }
//   }

//   ElectricityProviderEnum? _findMatchingEnum(BillService provider) {
//     try {
//       return ElectricityProviderEnum.values.firstWhere(
//         (e) => e.title?.toLowerCase().contains(
//           provider.displayName.toLowerCase().split(' ').first
//         ) == true,
//       );
//     } catch (e) {
//       return null;
//     }
//   }

//   // Input setters
//   void setMeterNo(String? value, {bool useController = false}) {
//     final trimmed = value?.trim();
//     if (meterNo != trimmed) {
//       meterNo = trimmed;
//       customerName = null; // Reset verification

//       if (useController && meterNo != null) {
//         phoneNumberController.text = meterNo!;
//       }

//       notifyListeners();

//       // Auto-verify if ready
//       if (hasMeterNo && hasProvider && hasAmount) {
//         Future.delayed(const Duration(milliseconds: 800), () {
//           if (hasMeterNo && hasProvider && hasAmount && !isVerifyingMeter.value) {
//             verifyMeter(isAutoVerification: true);
//           }
//         });
//       }
//     }
//   }

//   void setAmount(String value) {
//     final newAmount = num.tryParse(value) ?? 0;
//     if (amount != newAmount) {
//       amount = newAmount;
//       if (amountController.text != value) {
//         amountController.text = value;
//       }
//       notifyListeners();

//       // Auto-verify if ready
//       if (hasMeterNo && hasProvider && hasAmount) {
//         Future.delayed(const Duration(milliseconds: 800), () {
//           if (hasMeterNo && hasProvider && hasAmount && !isVerifyingMeter.value) {
//             verifyMeter(isAutoVerification: true);
//           }
//         });
//       }
//     }
//   }

//   void setMerchantPlan(String plan) {
//     if (merchantPlan != plan) {
//       merchantPlan = plan;
//       customerName = null; // Reset verification
//       notifyListeners();
//     }
//   }

//   void setBeneficiaryName(String value) {
//     beneficiaryName = value.trim();
//     notifyListeners();
//   }

//   void setElectricitySchedule(EScheduleType type) {
//     scheduleType.value = type;
//     notifyListeners();
//   }

//   /// Verify electricity meter
//   Future<bool> verifyMeter({bool isAutoVerification = false}) async {
//     if (!hasMeterNo || !hasProvider || amount <= 0) {
//       if (!isAutoVerification) {
//         showCustomToast('Please enter meter number, select provider, and enter amount');
//       }
//       return false;
//     }

//     isVerifyingMeter.value = true;
//     notifyListeners();

//     try {
//       final providerId = selectedProvider.value?.code ?? '';

//       final verificationData = await billsService.verifyElectricityMeter(
//         meterNumber: meterNo!,
//         providerId: providerId,
//         amount: amount.toString(),
//         merchantPlan: merchantPlan,
//       );

//       if (verificationData != null) {
//         customerName = verificationData['customerName'] ??
//                       verificationData['customer_name'] ??
//                       verificationData['name'];

//         if (!isAutoVerification) {
//           final message = 'Meter verified successfully${customerName != null ? ' for $customerName' : ''}';
//           showCustomToast(message);
//         }

//         return true;
//       } else {
//         customerName = null;
//         if (!isAutoVerification) {
//           showCustomToast('Meter verification failed');
//         }
//         return false;
//       }
//     } catch (e) {
//       customerName = null;
//       if (!isAutoVerification) {
//         showCustomToast('Meter verification failed');
//       }
//       return false;
//     } finally {
//       isVerifyingMeter.value = false;
//       notifyListeners();
//     }
//   }

//   /// Validate balance
//   Future<bool> hasSufficientBalance() async {
//     await financeVM.getWalletBalance();
//     final currentBalance = financeVM.getAvailableBalance();

//     if (amount <= currentBalance) {
//       return true;
//     } else {
//       showCustomToast('Insufficient balance for this transaction');
//       return false;
//     }
//   }

//   /// Purchase electricity
//   Future<bool> purchaseElectricity() async {
//     // Validation
//     if (!isFormValid) {
//       showCustomToast('Please complete all required fields');
//       return false;
//     }

//     if (!await hasSufficientBalance()) {
//       return false;
//     }

//     dropKeyboard();
//     startLoader();

//     try {
//       final userId = await getIt<AuthenticationRepository>().getUserId();
//       final providerId = selectedProvider.value?.code ?? '';

//       final request = ElectricityPurchaseRequest(
//         providerId: providerId,
//         meterNumber: meterNo!,
//         amount: amount,
//         merchantPlan: merchantPlan,
//         transactionPin: userService.transactionPin!,
//         userid: userId ?? '',
//       );

//       final success = await billsService.purchaseElectricity(request);

//       if (success) {
//         // Refresh wallet balance in background
//         financeVM.getWalletBalance();

//         // TODO: Handle scheduled payment if enabled
//         if (schedulePayment.value) {
//           debugPrint('Schedule payment requested for ${scheduleType.value.name}');
//         }

//         await navigationService.navigateToReplace(
//           Routes.transactionSuccessPageRoute,
//           argument: SuccessData(
//             amount: "₦${amount.toString()}",
//             rawAmount: amount.toString(),
//             title: 'Electricity Payment Successful',
//             transType: 'Electricity Bill',
//             recipient: meterNo!,
//             token: merchantToken,
//             subTitle: 'You have successfully paid ₦$amount for meter $meterNo${customerName != null ? ' ($customerName)' : ''}',
//           ),
//         );
//         return true;
//       } else {
//         showCustomToast('Transaction failed. Please try again.');
//         return false;
//       }
//     } catch (e) {
//       debugPrint('Electricity purchase error: $e');
//       showCustomToast('Transaction failed. Please try again.');
//       return false;
//     } finally {
//       stopLoader();
//     }
//   }

//   void clearForm() {
//     meterNo = null;
//     beneficiaryName = null;
//     customerName = null;
//     amount = 0;
//     selectedProvider.value = null;
//     selectedVariation = null;
//     schedulePayment.value = false;

//     phoneNumberController.clear();
//     amountController.clear();

//     notifyListeners();
//   }

//   void refresh() {
//     notifyListeners();
//   }

//   @override
//   void dispose() {
//     phoneNumberController.dispose();
//     amountController.dispose();
//     scheduleType.dispose();
//     electricityProviders.dispose();
//     selectedProvider.dispose();
//     schedulePayment.dispose();
//     isVerifyingMeter.dispose();
//     super.dispose();
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/enum/bills-enum.dart';
// import 'package:mxe_mobile/core/enum/eSchedule.dart';
// import 'package:mxe_mobile/core/model/request/bills-request.dart';
// import 'package:mxe_mobile/core/services/auth-repository.dart';
// import 'package:mxe_mobile/core/services/web-services/bill-services.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/widgets/toast.dart';
// import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

// /// Simplified Electricity ViewModel - UI state only, data handled by BillsService
// class BuyElectricityViewModel extends BaseViewModel {
//   final BillsService billsService = BillsService();
//   final FinanceViewModel financeVM = getIt<FinanceViewModel>();

//   // Controllers
//   final TextEditingController phoneNumberController = TextEditingController();
//   final TextEditingController amountController = TextEditingController();

//   // UI State
//   String? meterNo;
//   String? beneficiaryName;
//   String? customerName; // Verified customer name
//   String merchantPlan = 'Prepaid';
//   num amount = 0;
//   String? merchantToken; // Token from successful purchase

//   // Schedule payment state
//   final ValueNotifier<EScheduleType> scheduleType =
//       ValueNotifier(EScheduleType.month);
//   final ValueNotifier<bool> schedulePayment = ValueNotifier(false);

//   // Providers state
//   final ValueNotifier<List<BillService>> electricityProviders =
//       ValueNotifier([]);
//   final ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);
//   final ValueNotifier<bool> isVerifyingMeter = ValueNotifier(false);

//   // Legacy enum support (for existing UI)
//   ElectricityProviderEnum? selectedVariation;

//   // Validation
//   bool get hasAmount => amount > 100;
//   bool get hasMeterNo => meterNo.isNotNullNorEmpty && meterNo!.length >= 8;
//   bool get hasProvider =>
//       selectedVariation != null || selectedProvider.value != null;

//   bool get isFormValid => schedulePayment.value
//       ? hasMeterNo && hasProvider && hasAmount && scheduleType.value != null
//       : hasMeterNo && hasProvider && hasAmount;

//   /// Initialize - load electricity providers
//   Future<void> init() async {
//     try {
//       final providers = await billsService.getElectricityProviders();
//       electricityProviders.value = providers;
//       notifyListeners();
//     } catch (e) {
//       debugPrint('Error loading electricity providers: $e');
//       showCustomToast('Failed to load electricity providers');
//     }
//   }

//   /// Select provider using existing enum (for UI compatibility)
//   void setElectricityVariation(ElectricityProviderEnum variation) {
//     selectedVariation = variation;

//     // Try to find matching API provider
//     selectedProvider.value =
//         billsService.getElectricityProviderByEnum(variation);

//     customerName = null; // Reset verification
//     notifyListeners();

//     // Auto-verify if ready
//     if (hasMeterNo && hasProvider && hasAmount) {
//       verifyMeter(isAutoVerification: true);
//     }
//   }

//   /// Select provider directly (if using provider list)
//   void selectProvider(BillService provider) {
//     selectedProvider.value = provider;

//     // Try to find matching enum
//     selectedVariation = _findMatchingEnum(provider);

//     customerName = null; // Reset verification
//     notifyListeners();

//     // Auto-verify if ready
//     if (hasMeterNo && hasProvider && hasAmount) {
//       verifyMeter(isAutoVerification: true);
//     }
//   }

//   ElectricityProviderEnum? _findMatchingEnum(BillService provider) {
//     try {
//       return ElectricityProviderEnum.values.firstWhere(
//         (e) =>
//             e.title?.toLowerCase().contains(
//                 provider.displayName.toLowerCase().split(' ').first) ==
//             true,
//       );
//     } catch (e) {
//       return null;
//     }
//   }

//   // Input setters
//   void setMeterNo(String? value, {bool useController = false}) {
//     final trimmed = value?.trim();
//     if (meterNo != trimmed) {
//       meterNo = trimmed;
//       customerName = null; // Reset verification

//       if (useController && meterNo != null) {
//         phoneNumberController.text = meterNo!;
//       }

//       notifyListeners();

//       // Auto-verify if ready
//       if (hasMeterNo && hasProvider && hasAmount) {
//         Future.delayed(const Duration(milliseconds: 800), () {
//           if (hasMeterNo &&
//               hasProvider &&
//               hasAmount &&
//               !isVerifyingMeter.value) {
//             verifyMeter(isAutoVerification: true);
//           }
//         });
//       }
//     }
//   }

//   void setAmount(String value) {
//     final newAmount = num.tryParse(value) ?? 0;
//     if (amount != newAmount) {
//       amount = newAmount;
//       if (amountController.text != value) {
//         amountController.text = value;
//       }
//       notifyListeners();

//       // Auto-verify if ready
//       if (hasMeterNo && hasProvider && hasAmount) {
//         Future.delayed(const Duration(milliseconds: 800), () {
//           if (hasMeterNo &&
//               hasProvider &&
//               hasAmount &&
//               !isVerifyingMeter.value) {
//             verifyMeter(isAutoVerification: true);
//           }
//         });
//       }
//     }
//   }

//   void setMerchantPlan(String plan) {
//     if (merchantPlan != plan) {
//       merchantPlan = plan;
//       customerName = null; // Reset verification
//       notifyListeners();
//     }
//   }

//   void setBeneficiaryName(String value) {
//     beneficiaryName = value.trim();
//     notifyListeners();
//   }

//   void setElectricitySchedule(EScheduleType type) {
//     scheduleType.value = type;
//     notifyListeners();
//   }

//   /// Save current form data (called by UI before navigation)
//   void save() {
//     meterNo = phoneNumberController.text;
//     amount = num.tryParse(amountController.text) ?? amount;
//     debugPrint(
//         '💾 Saved electricity data: Meter=$meterNo, Provider=${selectedVariation?.title}, Amount=$amount');
//   }

//   /// Get/restore saved data (called by review page)
//   void get() {
//     phoneNumberController.text = meterNo ?? '';
//     amountController.text = amount.toString();
//     debugPrint('📥 Retrieved electricity data: Meter=$meterNo, Amount=$amount');
//   }

//   /// Verify electricity meter
//   Future<bool> verifyMeter({bool isAutoVerification = false}) async {
//     if (!hasMeterNo || !hasProvider || amount <= 0) {
//       if (!isAutoVerification) {
//         showCustomToast(
//             'Please enter meter number, select provider, and enter amount');
//       }
//       return false;
//     }
//     final providerId = selectedProvider.value?.code;
//     if (providerId == null || providerId.isEmpty) {
//       if (!isAutoVerification) {
//         showCustomToast('Please select a valid provider');
//       }
//       return false;
//     }

//     isVerifyingMeter.value = true;
//     notifyListeners();

//     try {
//       final providerId = selectedProvider.value?.code ?? '';

//       final verificationData = await billsService.verifyElectricityMeter(
//         meterNumber: meterNo!,
//         providerId: providerId,
//         amount: amount.toString(),
//         merchantPlan: merchantPlan,
//       );

//       if (verificationData != null) {
//         customerName = verificationData['customerName'] ??
//             verificationData['customer_name'] ??
//             verificationData['name'];

//         if (!isAutoVerification) {
//           final message =
//               'Meter verified successfully${customerName != null ? ' for $customerName' : ''}';
//           showCustomToast(message);
//         }

//         return true;
//       } else {
//         customerName = null;
//         if (!isAutoVerification) {
//           showCustomToast('Meter verification failed');
//         }
//         return false;
//       }
//     } catch (e) {
//       customerName = null;
//       if (!isAutoVerification) {
//         showCustomToast('Meter verification failed');
//       }
//       return false;
//     } finally {
//       isVerifyingMeter.value = false;
//       notifyListeners();
//     }
//   }

//   /// Validate balance
//   Future<bool> hasSufficientBalance() async {
//     await financeVM.getWalletBalance();
//     final currentBalance = financeVM.getAvailableBalance();

//     if (amount <= currentBalance) {
//       return true;
//     } else {
//       showCustomToast('Insufficient balance for this transaction');
//       return false;
//     }
//   }

//   /// Purchase electricity
//   Future<bool> purchaseElectricity() async {
//     // Validation
//     if (!isFormValid) {
//       showCustomToast('Please complete all required fields');
//       return false;
//     }

//     if (!await hasSufficientBalance()) {
//       return false;
//     }

//     dropKeyboard();
//     startLoader();

//     try {
//       final userId = await getIt<AuthenticationRepository>().getUserId();
//       final providerId = selectedProvider.value?.code ?? '';

//       final request = ElectricityPurchaseRequest(
//         providerId: providerId,
//         meterNumber: meterNo!,
//         amount: amount,
//         merchantPlan: merchantPlan,
//         transactionPin: userService.transactionPin!,
//         userid: userId ?? '',
//       );

//       final success = await billsService.purchaseElectricity(request);

//       if (success) {
//         // Refresh wallet balance in background
//         financeVM.getWalletBalance();

//         // TODO: Handle scheduled payment if enabled
//         if (schedulePayment.value) {
//           debugPrint(
//               'Schedule payment requested for ${scheduleType.value.name}');
//         }

//         await navigationService.navigateToReplace(
//           Routes.transactionSuccessPageRoute,
//           argument: SuccessData(
//             amount: "₦${amount.toString()}",
//             rawAmount: amount.toString(),
//             title: 'Electricity Payment Successful',
//             transType: 'Electricity Bill',
//             recipient: meterNo!,
//             token: merchantToken,
//             subTitle:
//                 'You have successfully paid ₦$amount for meter $meterNo${customerName != null ? ' ($customerName)' : ''}',
//           ),
//         );
//         return true;
//       } else {
//         showCustomToast('Transaction failed. Please try again.');
//         return false;
//       }
//     } catch (e) {
//       debugPrint('Electricity purchase error: $e');
//       showCustomToast('Transaction failed. Please try again.');
//       return false;
//     } finally {
//       stopLoader();
//     }
//   }

//   void clearForm() {
//     meterNo = null;
//     beneficiaryName = null;
//     customerName = null;
//     amount = 0;
//     selectedProvider.value = null;
//     selectedVariation = null;
//     schedulePayment.value = false;

//     phoneNumberController.clear();
//     amountController.clear();

//     notifyListeners();
//   }

//   void refresh() {
//     notifyListeners();
//   }

//   @override
//   void dispose() {
//     phoneNumberController.dispose();
//     amountController.dispose();
//     scheduleType.dispose();
//     electricityProviders.dispose();
//     selectedProvider.dispose();
//     schedulePayment.dispose();
//     isVerifyingMeter.dispose();
//     super.dispose();
//   }
// }

import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/core/enum/eSchedule.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/bills-repository.dart';
import 'package:mxe_mobile/core/services/web-services/bill-services.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

/// Simplified Electricity ViewModel - UI state only, data handled by BillsService
class BuyElectricityViewModel extends BaseViewModel {
  final BillsService billsService = BillsService();
  final FinanceViewModel financeVM = getIt<FinanceViewModel>();
  final bills = getIt<BillsRepository>(); // Add BillsRepository for data persistence

  // Controllers
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  // UI State
  String? meterNo;
  String? beneficiaryName;
  String? customerName; // Verified customer name
  String merchantPlan = 'Prepaid';
  num amount = 0;
  String? merchantToken; // Token from successful purchase

  // Schedule payment state
  final ValueNotifier<EScheduleType> scheduleType = ValueNotifier(EScheduleType.month);
  final ValueNotifier<bool> schedulePayment = ValueNotifier(false);

  // Providers state
  final ValueNotifier<List<BillService>> electricityProviders = ValueNotifier([]);
  final ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);
  final ValueNotifier<bool> isVerifyingMeter = ValueNotifier(false);
  
  // Legacy enum support (for existing UI)
  ElectricityProviderEnum? selectedVariation;

  // Validation
  bool get hasAmount => amount > 100;
  bool get hasMeterNo => meterNo.isNotNullNorEmpty && meterNo!.length >= 8;
  bool get hasProvider => selectedVariation != null || selectedProvider.value != null;
  
  bool get isFormValid => schedulePayment.value
      ? hasMeterNo && hasProvider && hasAmount && scheduleType.value != null
      : hasMeterNo && hasProvider && hasAmount;

  /// Initialize - load electricity providers
  Future<void> init() async {
    try {
      // Initialize finance data FIRST to ensure balance is loaded
      debugPrint('🏦 Initializing FinanceViewModel for Electricity...');
      await financeVM.init();
      
      final providers = await billsService.getElectricityProviders();
      electricityProviders.value = providers;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading electricity providers: $e');
      showCustomToast('Failed to load electricity providers');
    }
  }

  /// Select provider using existing enum (for UI compatibility)
  void setElectricityVariation(ElectricityProviderEnum variation) {
    selectedVariation = variation;
    
    // Try to find matching API provider
    selectedProvider.value = billsService.getElectricityProviderByEnum(variation);
    
    customerName = null; // Reset verification
    notifyListeners();
    
    // Auto-verify if ready
    if (hasMeterNo && hasProvider && hasAmount) {
      verifyMeter(isAutoVerification: true);
    }
  }

  /// Select provider directly (if using provider list)
  void selectProvider(BillService provider) {
    selectedProvider.value = provider;
    
    // Try to find matching enum
    selectedVariation = _findMatchingEnum(provider);
    
    customerName = null; // Reset verification
    notifyListeners();
    
    // Auto-verify if ready
    if (hasMeterNo && hasProvider && hasAmount) {
      verifyMeter(isAutoVerification: true);
    }
  }

  ElectricityProviderEnum? _findMatchingEnum(BillService provider) {
    try {
      return ElectricityProviderEnum.values.firstWhere(
        (e) => e.title?.toLowerCase().contains(
          provider.displayName.toLowerCase().split(' ').first
        ) == true,
      );
    } catch (e) {
      return null;
    }
  }

  // Input setters
  void setMeterNo(String? value, {bool useController = false}) {
    final trimmed = value?.trim();
    if (meterNo != trimmed) {
      meterNo = trimmed;
      customerName = null; // Reset verification
      
      if (useController && meterNo != null) {
        phoneNumberController.text = meterNo!;
      }
      
      notifyListeners();
      
      // Auto-verify if ready
      if (hasMeterNo && hasProvider && hasAmount) {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (hasMeterNo && hasProvider && hasAmount && !isVerifyingMeter.value) {
            verifyMeter(isAutoVerification: true);
          }
        });
      }
    }
  }

  void setAmount(String value) {
    final newAmount = num.tryParse(value) ?? 0;
    if (amount != newAmount) {
      amount = newAmount;
      if (amountController.text != value) {
        amountController.text = value;
      }
      notifyListeners();
      
      // Auto-verify if ready
      if (hasMeterNo && hasProvider && hasAmount) {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (hasMeterNo && hasProvider && hasAmount && !isVerifyingMeter.value) {
            verifyMeter(isAutoVerification: true);
          }
        });
      }
    }
  }

  void setMerchantPlan(String plan) {
    if (merchantPlan != plan) {
      merchantPlan = plan;
      customerName = null; // Reset verification
      notifyListeners();
    }
  }

  void setBeneficiaryName(String value) {
    beneficiaryName = value.trim();
    notifyListeners();
  }

  void setElectricitySchedule(EScheduleType type) {
    scheduleType.value = type;
    notifyListeners();
  }

  /// Save current form data (called by UI before navigation)
  void save() {
    // Save to BillsRepository for persistence across pages
    bills.meterNo = phoneNumberController.text;
    bills.amount = num.tryParse(amountController.text) ?? amount;
    bills.selectedElectricityProvider = selectedProvider.value;
    bills.electricityProviderEnum = selectedVariation;
    bills.schedulePayment = schedulePayment.value;
    bills.scheduleType = scheduleType.value;
    
    debugPrint('💾 Saved electricity data to repository: Meter=${bills.meterNo}, Provider=${selectedVariation?.title}, Amount=${bills.amount}');
  }

  /// Get/restore saved data (called by review page)
  void get() {
    // Restore data from BillsRepository
    meterNo = bills.meterNo;
    amount = bills.amount ?? 0;
    selectedProvider.value = bills.selectedElectricityProvider;
    selectedVariation = bills.electricityProviderEnum;
    schedulePayment.value = bills.schedulePayment ?? false;
    scheduleType.value = bills.scheduleType ?? EScheduleType.month;
    
    // Update controllers
    phoneNumberController.text = meterNo ?? '';
    amountController.text = amount > 0 ? amount.toString() : '';
    
    debugPrint('📥 Retrieved electricity data from repository: Meter=$meterNo, Amount=$amount, Provider=${selectedVariation?.title}');
    notifyListeners();
  }

  /// Verify electricity meter
  Future<bool> verifyMeter({bool isAutoVerification = false}) async {
    if (!hasMeterNo || !hasProvider || amount <= 0) {
      if (!isAutoVerification) {
        showCustomToast('Please enter meter number, select provider, and enter amount');
      }
      return false;
    }

    isVerifyingMeter.value = true;
    notifyListeners();

    try {
      final providerId = selectedProvider.value?.code ?? '';
      
      final verificationData = await billsService.verifyElectricityMeter(
        meterNumber: meterNo!,
        providerId: providerId,
        amount: amount.toString(),
        merchantPlan: merchantPlan,
      );

      if (verificationData != null) {
        customerName = verificationData['customerName'] ?? 
                      verificationData['customer_name'] ?? 
                      verificationData['name'];

        if (!isAutoVerification) {
          final message = 'Meter verified successfully${customerName != null ? ' for $customerName' : ''}';
          showCustomToast(message);
        }
        
        return true;
      } else {
        customerName = null;
        if (!isAutoVerification) {
          showCustomToast('Meter verification failed');
        }
        return false;
      }
    } catch (e) {
      customerName = null;
      if (!isAutoVerification) {
        showCustomToast('Meter verification failed');
      }
      return false;
    } finally {
      isVerifyingMeter.value = false;
      notifyListeners();
    }
  }

  /// Validate balance
  Future<bool> hasSufficientBalance() async {
    await financeVM.getWalletBalance();
    final currentBalance = financeVM.walletBalanceNGN.value;

    debugPrint('🔍 ELECTRICITY BALANCE CHECK: Required=$amount, Available=$currentBalance');

    if (amount <= currentBalance) {
      return true;
    } else {
      showCustomToast('Insufficient balance for this transaction');
      return false;
    }
  }

  /// Purchase electricity
  Future<bool> purchaseElectricity() async {
    // Validation
    if (!isFormValid) {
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
      final providerId = selectedProvider.value?.code ?? '';

      final request = ElectricityPurchaseRequest(
        providerId: providerId,
        meterNumber: meterNo!,
        amount: amount,
        merchantPlan: merchantPlan,
        transactionPin: userService.transactionPin!,
        userid: userId ?? '',
      );

      final success = await billsService.purchaseElectricity(request);

      if (success) {
        // Refresh wallet balance in background
        financeVM.getWalletBalance();

        // TODO: Handle scheduled payment if enabled
        if (schedulePayment.value) {
          debugPrint('Schedule payment requested for ${scheduleType.value.name}');
        }

        await navigationService.navigateToReplace(
          Routes.transactionSuccessPageRoute,
          argument: SuccessData(
            amount: "₦${amount.toString()}",
            rawAmount: amount.toString(),
            title: 'Electricity Payment Successful',
            transType: 'Electricity Bill',
            recipient: meterNo!,
            token: merchantToken,
            subTitle: 'You have successfully paid ₦$amount for meter $meterNo${customerName != null ? ' ($customerName)' : ''}',
          ),
        );
        return true;
      } else {
        showCustomToast('Transaction failed. Please try again.');
        return false;
      }
    } catch (e) {
      debugPrint('Electricity purchase error: $e');
      showCustomToast('Transaction failed. Please try again.');
      return false;
    } finally {
      stopLoader();
    }
  }

  void clearForm() {
    meterNo = null;
    beneficiaryName = null;
    customerName = null;
    amount = 0;
    selectedProvider.value = null;
    selectedVariation = null;
    schedulePayment.value = false;

    phoneNumberController.clear();
    amountController.clear();

    notifyListeners();
  }

  void refresh() {
    notifyListeners();
  }

  @override
  void dispose() {
    phoneNumberController.dispose();
    amountController.dispose();
    scheduleType.dispose();
    electricityProviders.dispose();
    selectedProvider.dispose();
    schedulePayment.dispose();
    isVerifyingMeter.dispose();
    super.dispose();
  }
}