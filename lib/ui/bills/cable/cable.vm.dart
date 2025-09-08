// import 'dart:convert';

// import 'package:flutter/cupertino.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/enum/eSchedule.dart';
// import 'package:mxe_mobile/core/model/request/bills-request.dart';
// import 'package:mxe_mobile/core/model/request/schedulePaymentRequest.dart';
// import 'package:mxe_mobile/core/services/bills-repository.dart';
// import 'package:mxe_mobile/core/services/web-services/bills-services.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
// import 'package:mxe_mobile/ui/profile/schedule-payment/schedule-payment.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/widgets/toast.dart';
// import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

// class PayCableViewModel extends BaseViewModel {
//   // Dependencies
//   final bills = getIt<BillsRepository>();
//   final finance = getIt<FinanceViewModel>();
//   final billsApi = getIt<BillsApiService>();

//   // Controllers
//   final TextEditingController phoneNumberController = TextEditingController();

//   // State Variables
//   final ValueNotifier<EScheduleType?> scheduleType =
//       ValueNotifier(EScheduleType.month);
//   final ValueNotifier<List<BillService>> cableProviders = ValueNotifier([]);
//   final ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);
//   final ValueNotifier<List<CablePlan>> cablePlans = ValueNotifier([]);
//   final ValueNotifier<CablePlan?> selectedPlan = ValueNotifier(null);
//   final ValueNotifier<bool> isLoadingPlans = ValueNotifier(false);
//   final ValueNotifier<bool> schedulePayment = ValueNotifier(false);

//   // Private state
//   final Map<String, List<CablePlan>> _plansCache = {};
//   String? _currentFetchingProvider;

//   // Properties
//   String? smartCard;
//   String? beneficiaryName;
//   num amount = 0;

//   // Getters
//   bool get hasSmartCardNo =>
//       smartCard.isNotNullNorEmpty && smartCard!.length > 8;
//   bool get hasCableProvider => selectedProvider.value != null;
//   bool get hasCablePlan => selectedPlan.value != null;
//   bool _isCreatingSchedule = false;

//   // bool get isValidInputs => schedulePayment.value
//   //     ? hasSmartCardNo &&
//   //         hasCableProvider &&
//   //         hasCablePlan &&
//   //         beneficiaryName.isNotNullNorEmpty
//   //     : hasSmartCardNo && hasCableProvider && hasCablePlan;

//   // bool get isValidInputs => schedulePayment.value
//   //     ? hasSmartCardNo &&
//   //         hasCableProvider &&
//   //         hasCablePlan &&
//   //         scheduleType.value != null // Optional: validate schedule is selected
//   //     : hasSmartCardNo && hasCableProvider && hasCablePlan;

//   bool get isValidInputs {
//     final hasBasicRequirements =
//         hasSmartCardNo && hasCableProvider && hasCablePlan;

//     if (!schedulePayment.value) {
//       return hasBasicRequirements;
//     }

//     // For scheduled payments, also validate schedule type
//     return hasBasicRequirements && scheduleType.value != null;
//   }

//   // =============================================================================
//   // INITIALIZATION
//   // =============================================================================

//   Future<void> init() async {
//     debugPrint("🚀 PayCableViewModel.init() called");

//     // 1. Load cached providers first (INSTANT) - like airtime does
//     _loadCachedProvidersInstantly();

//     // 2. Notify listeners immediately so UI updates
//     notifyListeners();

//     // 3. Fetch fresh data in background only if needed
//     if (!appCache.isCableProvidersCacheFresh) {
//       await _fetchFreshProvidersInBackground();
//     }
//   }

//   Future<void> fetchCableProviders() async {
//     debugPrint("🔍 Fetching cable providers...");

//     // 1. Load cached providers first (INSTANT)
//     _loadCachedProvidersInstantly();
//     notifyListeners();

//     // 2. Check if we need to fetch fresh data
//     if (!appCache.isCableProvidersCacheFresh) {
//       await _fetchFreshProvidersInBackground();
//     }
//   }

//   void _loadCachedProvidersInstantly() {
//     try {
//       final cachedProviders = appCache.getCachedCableProviders();
//       if (cachedProviders != null && cachedProviders.isNotEmpty) {
//         cableProviders.value = cachedProviders;
//         debugPrint("⚡ Loaded ${cachedProviders.length} cached cable providers");
//       }
//     } catch (e) {
//       debugPrint("❌ Error loading cached cable providers: $e");
//     }
//   }

//   Future<void> _fetchFreshProvidersInBackground() async {
//     try {
//       debugPrint("🔄 Fetching fresh cable providers in background...");
//       final res = await billsApi.getAllCableProviders();

//       if (res.success == true && res.data != null) {
//         final rawProviders = res.data as List;
//         final validProviders = _parseValidProviders(rawProviders);

//         // Only update if we got valid providers
//         if (validProviders.isNotEmpty) {
//           cableProviders.value = validProviders;
//           appCache.cacheCableProviders(validProviders);
//           notifyListeners();
//           debugPrint(
//               "✅ Updated ${validProviders.length} cable providers in background");
//         }
//       }
//     } catch (e) {
//       debugPrint("❌ Background cable providers fetch failed: $e");
//       // Don't show error - this is background operation
//     }
//   }

//   List<BillService> _parseValidProviders(List rawProviders) {
//     final List<BillService> providers = [];

//     for (var providerData in rawProviders) {
//       try {
//         final provider = BillService.fromJson(providerData);
//         if (provider.name?.isNotEmpty == true &&
//             provider.displayName?.isNotEmpty == true &&
//             provider.code?.isNotEmpty == true) {
//           providers.add(provider);
//         }
//       } catch (e) {
//         debugPrint("⚠️ Failed to parse provider: $providerData, error: $e");
//       }
//     }

//     return providers;
//   }

//   // =============================================================================
//   // PROVIDER & PLAN SELECTION
//   // =============================================================================

//   Future<void> selectProvider(BillService provider) async {
//     debugPrint(
//         "🎯 Cable provider selected: ${provider.displayName} (${provider.code})");

//     selectedProvider.value = provider;
//     selectedPlan.value = null;
//     amount = 0;

//     await _loadPlansForProvider(provider.code ?? "");
//     notifyListeners();
//   }

//   Future<void> _loadPlansForProvider(String providerId) async {
//     if (_plansCache.containsKey(providerId)) {
//       debugPrint("🔄 Loading cable plans from cache for $providerId");
//       cablePlans.value = _plansCache[providerId]!;
//       return;
//     }

//     await fetchCablePlans(providerId);
//   }

//   void selectPlan(CablePlan plan) {
//     debugPrint(
//         "📦 Cable plan selected: ${plan.serviceName} - ₦${plan.servicePrice}");
//     selectedPlan.value = plan;
//     amount = plan.servicePrice;
//     notifyListeners();
//   }

//   Future<void> fetchCablePlans(String providerId) async {
//     if (_shouldSkipFetch(providerId)) return;

//     _startPlansFetch(providerId);

//     try {
//       final plans = await _fetchPlansFromAPI(providerId);
//       _handleSuccessfulPlansFetch(providerId, plans);
//     } catch (e) {
//       _handlePlansFetchError(e);
//     } finally {
//       _completePlansFetch();
//     }
//   }

//   bool _shouldSkipFetch(String providerId) {
//     if (_currentFetchingProvider == providerId) {
//       debugPrint(
//           "⚠️ Already fetching cable plans for $providerId, skipping...");
//       return true;
//     }

//     if (providerId.isEmpty) {
//       debugPrint("❌ Provider ID is empty");
//       showCustomToast("Invalid provider selected");
//       return true;
//     }

//     return false;
//   }

//   void _startPlansFetch(String providerId) {
//     _currentFetchingProvider = providerId;
//     isLoadingPlans.value = true;
//     cablePlans.value = [];
//     debugPrint("🔍 Fetching cable plans for provider: $providerId");
//   }

//   Future<List<CablePlan>> _fetchPlansFromAPI(String providerId) async {
//     final res = await billsApi.getCablePlans(providerId);
//     debugPrint("📊 Cable plans API Response success: ${res.success}");

//     if (res.success != true || res.data == null) {
//       final errorMsg = res.message ?? "Failed to load cable plans";
//       debugPrint("❌ API error: $errorMsg");
//       throw Exception(errorMsg);
//     }

//     return _parsePlansFromResponse(res.data as List);
//   }

//   List<CablePlan> _parsePlansFromResponse(List rawPlans) {
//     debugPrint("📦 Raw cable plans count: ${rawPlans.length}");
//     final List<CablePlan> plans = [];

//     for (var planData in rawPlans) {
//       try {
//         plans.add(CablePlan.fromJson(planData));
//       } catch (e) {
//         debugPrint("⚠️ Failed to parse cable plan: $planData, error: $e");
//       }
//     }

//     if (plans.isEmpty) {
//       throw Exception("No cable plans available for this provider");
//     }

//     return plans;
//   }

//   void _handleSuccessfulPlansFetch(String providerId, List<CablePlan> plans) {
//     _plansCache[providerId] = plans;
//     cablePlans.value = plans;
//     debugPrint("✅ Successfully loaded ${plans.length} cable plans");
//   }

//   void _handlePlansFetchError(dynamic error) {
//     debugPrint("❌ Exception loading cable plans: $error");
//     final message = error.toString().contains("No cable plans available")
//         ? error.toString()
//         : "Failed to load cable plans. Please try again.";
//     showCustomToast(message);
//   }

//   void _completePlansFetch() {
//     _currentFetchingProvider = null;
//     isLoadingPlans.value = false;
//     notifyListeners();
//   }

//   // =============================================================================
//   // USER INPUT MANAGEMENT
//   // =============================================================================

//   void setSmartCardNo(String? p, {bool useController = false}) {
//     smartCard = p?.trim();
//     if (useController && smartCard != null) {
//       phoneNumberController.text = smartCard!;
//     }
//     notifyListeners();
//   }

//   void setAmount(String v) {
//     amount = num.tryParse(v) ?? 0;
//     notifyListeners();
//   }

//   void setBeneficiaryName(String v) {
//     beneficiaryName = v.trim();
//     notifyListeners();
//   }

//   void setSchedule(EScheduleType v) {
//     scheduleType.value = v;
//     notifyListeners();
//   }

//   // =============================================================================
//   // PURCHASE FLOW
//   // =============================================================================

//   Future<bool> purchaseCable() async {
//     debugPrint("🚀 Starting cable purchase...");

//     if (!_canProceedWithPurchase()) return false;

//     final balanceError = await hasSufficientBalance();
//     if (balanceError != null) {
//       debugPrint("❌ Insufficient balance: $balanceError");
//       showCustomToast(balanceError);
//       return false;
//     }

//     return await _executePurchase();
//   }

//   bool _canProceedWithPurchase() {
//     if (isLoading) {
//       debugPrint("⚠️ Transaction already in progress");
//       return false;
//     }

//     if (!isValidInputs) {
//       debugPrint("❌ Validation failed - missing required fields");
//       showCustomToast("Please complete all required fields");
//       return false;
//     }

//     return true;
//   }

//   Future<bool> _executePurchase() async {
//     debugPrint("✅ Pre-flight checks passed, starting transaction...");
//     startLoader();

//     try {
//       _logPurchaseDetails();
//       final success = await _submitPurchaseRequest();

//       if (success) {
//         await finance.getWalletBalance();

//         if (schedulePayment.value && !_isCreatingSchedule) {
//           await _createScheduledPaymentSafely();
//         }

//         await _navigateToSuccessPage();
//         _saveBeneficiaryInBackground();
//       }

//       return success;
//     } catch (e, stackTrace) {
//       _handlePurchaseError(e, stackTrace);
//       return false;
//     } finally {
//       stopLoader();
//     }
//   }

// // Replace _createScheduledPaymentSafely method in PayCableViewModel

//   Future<void> _createScheduledPaymentSafely() async {
//     if (_isCreatingSchedule) {
//       debugPrint("⚠️ Schedule creation already in progress, skipping...");
//       return;
//     }

//     _isCreatingSchedule = true;

//     try {
//       debugPrint("🔄 Creating scheduled payment...");

//       final scheduleVM = getIt<SchedulePaymentViewModel>();
//       final userId = userService.userCredentials.value.id;

//       // Validate required data
//       if (userId?.isEmpty == true) {
//         throw Exception("User ID is missing");
//       }

//       if (selectedPlan.value?.servicePrice == null) {
//         throw Exception("Plan price is missing");
//       }

//       if (selectedProvider.value?.displayName?.isEmpty == true) {
//         throw Exception("Provider name is missing");
//       }

//       if (smartCard?.isEmpty == true) {
//         throw Exception("Smart card number is missing");
//       }

//       // ✅ CREATE PAYLOAD DIRECTLY WITH CORRECT BACKEND ENUMS
//       final scheduleData = {
//         "userId": userId!,
//         "amount": selectedPlan.value!.servicePrice,
//         "runningStatus": true,
//         "paymentType": "Cable", // ✅ Matches ScheduledTypes.Cable
//         "duration": _getProperDurationEnum(
//             scheduleType.value), // ✅ "Every Week" or "Every Month"
//         "provider": _getProperProviderEnum(
//             selectedProvider.value!.displayName!), // ✅ "DSTV", "GOTV", etc.
//         "deviceNumber": smartCard!,
//         "deviceType": "decoder",
//         "phoneNumber": userService.userCredentials.value.phoneNumber ?? "",
//         "product_id": selectedPlan.value?.code ?? "",
//         // ✅ NO EMPTY FIELDS - backend doesn't like them
//       };

//       debugPrint("📤 Fixed Schedule data: ${jsonEncode(scheduleData)}");

//       final result = await scheduleVM.createSchedule(scheduleData);

//       if (result) {
//         debugPrint("✅ Schedule created successfully");
//         showCustomToast("Auto-payment scheduled successfully!", success: true);
//       } else {
//         debugPrint("⚠️ Schedule creation failed");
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

// // ✅ Helper method to convert duration to backend enum
//   String _getProperDurationEnum(EScheduleType? scheduleType) {
//     switch (scheduleType) {
//       case EScheduleType.week:
//         return "Every Week"; // ✅ Matches ReminderFrequency.EVERY_WEEK
//       case EScheduleType.month:
//         return "Every Month"; // ✅ Matches ReminderFrequency.EVERY_MONTH
//       case null:
//         return "Every Month"; // ✅ Default fallback
//     }
//   }

// // ✅ Helper method to convert provider to backend enum
//   String _getProperProviderEnum(String providerName) {
//     switch (providerName.toUpperCase()) {
//       case 'DSTV':
//         return "DSTV"; // ✅ Matches ScheduledTypesProvider.DSTV
//       case 'GOTV':
//         return "GOTV"; // ✅ Matches ScheduledTypesProvider.GOTV
//       case 'STARTIMES':
//         return "STARTIMES"; // ✅ Matches ScheduledTypesProvider.STARTIMES
//       default:
//         return providerName.toUpperCase(); // ✅ Fallback to uppercase
//     }
//   }

//   void _logPurchaseDetails() {
//     debugPrint("📋 Cable purchase details:");
//     debugPrint("   Smart Card: $smartCard");
//     debugPrint("   Provider: ${selectedProvider.value?.displayName}");
//     debugPrint("   Plan: ${selectedPlan.value?.serviceName}");
//     debugPrint("   Amount: ₦${selectedPlan.value?.servicePrice}");
//   }

//   Future<bool> _submitPurchaseRequest() async {
//     final userId = userService.userCredentials.value.id;
//     final transactionPin = userService.transactionPin;

//     if (userId?.isEmpty != false) {
//       throw Exception("User authentication failed");
//     }

//     if (transactionPin?.isEmpty != false) {
//       throw Exception("Transaction PIN not set");
//     }

//     final request = CablePurchaseRequest(
//       providerId: selectedProvider.value!.code!,
//       smartCardNumber: smartCard!,
//       cablePlanId: selectedPlan.value!.code,
//       transactionPin: transactionPin!,
//       userid: userId!,
//       amount: selectedPlan.value!.servicePrice,
//     );

//     debugPrint("🌐 Making API call to purchase cable...");
//     debugPrint("📤 Request payload: ${request.toJson()}");

//     final response = await billsApi.purchaseCable(request);

//     debugPrint(
//         "📊 Purchase response: Success=${response.success}, Message=${response.message}");

//     if (response.success == true) {
//       debugPrint("🎉 Cable purchase successful!");
//       return true;
//     } else {
//       throw Exception(response.message ?? "Cable purchase failed");
//     }
//   }

//   Future<void> _createScheduledPayment() async {
//     try {
//       debugPrint("🔄 Creating scheduled payment...");

//       final scheduleVM = getIt<SchedulePaymentViewModel>();
//       final userId = userService.userCredentials.value.id;

//       final request = SchedulePaymentRequest(
//         userId: userId ?? "",
//         amount: selectedPlan.value?.servicePrice ?? 0,
//         runningStatus: true, // ✅ FIXED: was 'runningsatus'
//         paymentType: "Cable",
//         duration:
//             scheduleType.value?.name ?? "month",

//         provider: selectedProvider.value?.displayName ?? "Unknown",
//         deviceNumber: smartCard ?? "",
//         deviceType: "decoder",
//         phoneNumber: userService.userCredentials.value.phoneNumber ?? "",
//         product_id: selectedPlan.value?.code ?? "",
//       );

//       debugPrint("📤 Schedule data: ${jsonEncode(request.toJson())}");

//       final result = await scheduleVM.createSchedule(request.toJson());

//       if (result) {
//         debugPrint("✅ Schedule created successfully");
//       } else {
//         debugPrint("⚠️ Schedule creation failed");
//       }
//     } catch (e) {
//       debugPrint("❌ DioError in createSchedulePayment: $e");
//       debugPrint("⚠️ Schedule creation failed");
//       // Don't throw - this shouldn't block the main transaction
//     }
//   }

//   void _handlePurchaseError(dynamic e, StackTrace stackTrace) {
//     debugPrint("❌ Cable purchase failed: $e");
//     debugPrintStack(stackTrace: stackTrace);

//     String userMessage = e.toString();
//     if (userMessage.startsWith("Exception: ")) {
//       userMessage = userMessage.substring(11);
//     }

//     showError(null, msg: userMessage);
//   }

//   void _saveBeneficiaryInBackground() {
//     if (schedulePayment.value && beneficiaryName?.isNotEmpty == true) {
//       debugPrint("💾 Saving beneficiary in background: $beneficiaryName");
//       _saveBeneficiaryIfRequested().catchError((error) {
//         debugPrint("⚠️ Beneficiary save failed (non-critical): $error");
//       });
//     }
//   }

//   Future<void> _saveBeneficiaryIfRequested() async {
//     if (!schedulePayment.value || beneficiaryName?.isEmpty == true) {
//       return;
//     }

//     try {
//       debugPrint("💾 Saving beneficiary: $beneficiaryName");
//       // TODO: Implement actual beneficiary save API call
//       debugPrint("✅ Beneficiary saved successfully");
//     } catch (e) {
//       debugPrint("⚠️ Failed to save beneficiary: $e");
//     }
//   }

//   Future<void> _navigateToSuccessPage() async {
//     final successData = SuccessData(
//       amount: 'NGN ${selectedPlan.value!.servicePrice.toString()}',
//       title: "Cable Payment Successful",
//       transType: "Cable Subscription",
//       recipient: smartCard!,
//       subTitle:
//           "You have successfully paid for ${selectedPlan.value!.serviceName} on card $smartCard",
//     );

//     await navigationService.navigateToReplace(
//       Routes.transactionSuccessPageRoute,
//       argument: successData,
//     );
//   }

//   // =============================================================================
//   // VALIDATION & UTILITIES
//   // =============================================================================

//   Future<String?> hasSufficientBalance() async {
//     await finance.getWalletBalance();
//     final balance = finance.getAvailableBalance();
//     final requiredAmount = selectedPlan.value?.servicePrice ?? amount;

//     debugPrint("💰 Balance check: ₦$balance vs ₦$requiredAmount");
//     return (requiredAmount <= balance) ? null : "Insufficient balance";
//   }

//   void save() {
//     bills.beneficiaryName = beneficiaryName;
//     bills.saveBeneficiary = schedulePayment.value;
//     bills.smartCardNo = smartCard;
//     bills.amount = amount;
//     bills.selectedCableProvider = selectedProvider.value;
//     bills.selectedCablePlan = selectedPlan.value;

//     // ✅ Add this line to preserve schedule type
//     bills.scheduleType = schedulePayment.value ? scheduleType.value : null;
//   }

//   void loadPrevious() {
//     beneficiaryName = bills.beneficiaryName;
//     schedulePayment.value = bills.saveBeneficiary ?? false;
//     smartCard = bills.smartCardNo;
//     amount = bills.amount;
//     selectedProvider.value = bills.selectedCableProvider;
//     selectedPlan.value = bills.selectedCablePlan;

//     // ✅ Restore previously selected schedule type
//     scheduleType.value = bills.scheduleType;

//     if (smartCard != null) {
//       phoneNumberController.text = smartCard!;
//     }
//     notifyListeners();
//   }

//   void clearCache() {
//     _plansCache.clear();
//     debugPrint("🗑️ Cable plans cache cleared");
//   }

//   void refresh() {
//     notifyListeners();
//   }

//   // =============================================================================
//   // CLEANUP
//   // =============================================================================

//   @override
//   void dispose() {
//     _isCreatingSchedule = false;
//     phoneNumberController.dispose();
//     scheduleType.dispose();
//     cableProviders.dispose();
//     selectedProvider.dispose();
//     cablePlans.dispose();
//     selectedPlan.dispose();
//     isLoadingPlans.dispose();
//     schedulePayment.dispose();
//     super.dispose();
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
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

// /// Simplified Cable ViewModel - UI state only, data handled by BillsService
// class PayCableViewModel extends BaseViewModel {
//   final BillsService billsService = BillsService();
//   final FinanceViewModel financeVM = getIt<FinanceViewModel>();

//   // Controllers
//   final TextEditingController phoneNumberController = TextEditingController();

//   // UI State
//   String? smartCard;
//   String? beneficiaryName;
//   num amount = 0;

//   // Schedule payment state
//   final ValueNotifier<EScheduleType?> scheduleType = ValueNotifier(EScheduleType.month);
//   final ValueNotifier<bool> schedulePayment = ValueNotifier(false);

//   // Providers and Plans
//   final ValueNotifier<List<BillService>> cableProviders = ValueNotifier([]);
//   final ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);
//   final ValueNotifier<List<CablePlan>> cablePlans = ValueNotifier([]);
//   final ValueNotifier<CablePlan?> selectedPlan = ValueNotifier(null);
//   final ValueNotifier<bool> isLoadingPlans = ValueNotifier(false);

//   // Validation
//   bool get hasSmartCardNo => smartCard.isNotNullNorEmpty && smartCard!.length > 8;
//   bool get hasCableProvider => selectedProvider.value != null;
//   bool get hasCablePlan => selectedPlan.value != null;

//   bool get isValidInputs {
//     final hasBasicRequirements = hasSmartCardNo && hasCableProvider && hasCablePlan;

//     if (!schedulePayment.value) {
//       return hasBasicRequirements;
//     }

//     // For scheduled payments, also validate schedule type
//     return hasBasicRequirements && scheduleType.value != null;
//   }

//   /// Initialize - load cable providers
//   Future<void> init() async {
//     try {
//       final providers = await billsService.getCableProviders();
//       cableProviders.value = providers;
//       notifyListeners();
//     } catch (e) {
//       debugPrint('Error loading cable providers: $e');
//       showCustomToast('Failed to load cable providers');
//     }
//   }

//   /// Select provider and load plans
//   Future<void> selectProvider(BillService provider) async {
//     selectedProvider.value = provider;
//     selectedPlan.value = null;
//     amount = 0;
//     cablePlans.value = [];

//     notifyListeners();
//     await loadCablePlans(provider.code ?? '');
//   }

//   /// Load cable plans for selected provider
//   Future<void> loadCablePlans(String providerId) async {
//     if (providerId.isEmpty) return;

//     isLoadingPlans.value = true;
//     notifyListeners();

//     try {
//       final plans = await billsService.getCablePlans(providerId);
//       cablePlans.value = plans;

//       if (plans.isEmpty) {
//         showCustomToast('No cable plans available for this provider');
//       }
//     } catch (e) {
//       debugPrint('Error loading cable plans: $e');
//       showCustomToast('Failed to load cable plans');
//     } finally {
//       isLoadingPlans.value = false;
//       notifyListeners();
//     }
//   }

//   /// Select cable plan
//   void selectPlan(CablePlan plan) {
//     selectedPlan.value = plan;
//     amount = plan.servicePrice;
//     notifyListeners();
//   }

//   // Input setters
//   void setSmartCardNo(String? p, {bool useController = false}) {
//     smartCard = p?.trim();
//     if (useController && smartCard != null) {
//       phoneNumberController.text = smartCard!;
//     }
//     notifyListeners();
//   }

//   void setBeneficiaryName(String v) {
//     beneficiaryName = v.trim();
//     notifyListeners();
//   }

//   void setSchedule(EScheduleType v) {
//     scheduleType.value = v;
//     notifyListeners();
//   }

//   /// Validate balance
//   Future<bool> hasSufficientBalance() async {
//     await financeVM.getWalletBalance();
//     final currentBalance = financeVM.getAvailableBalance();
//     final requiredAmount = selectedPlan.value?.servicePrice ?? amount;

//     if (requiredAmount <= currentBalance) {
//       return true;
//     } else {
//       showCustomToast('Insufficient balance for this transaction');
//       return false;
//     }
//   }

//   /// Purchase cable subscription
//   Future<bool> purchaseCable() async {
//     // Validation
//     if (!isValidInputs) {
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

//       final request = CablePurchaseRequest(
//         providerId: selectedProvider.value!.code!,
//         smartCardNumber: smartCard!,
//         cablePlanId: selectedPlan.value!.code,
//         transactionPin: userService.transactionPin!,
//         userid: userId ?? '',
//         amount: selectedPlan.value!.servicePrice,
//       );

//       final success = await billsService.purchaseCable(request);

//       if (success) {
//         // Refresh wallet balance in background
//         financeVM.getWalletBalance();

//         // TODO: Handle scheduled payment if enabled
//         if (schedulePayment.value) {
//           // Implement scheduled payment logic here
//           debugPrint('Schedule payment requested for ${scheduleType.value?.name}');
//         }

//         await navigationService.navigateToReplace(
//           Routes.transactionSuccessPageRoute,
//           argument: SuccessData(
//             amount: 'NGN ${selectedPlan.value!.servicePrice.toString()}',
//             title: "Cable Payment Successful",
//             transType: "Cable Subscription",
//             recipient: smartCard!,
//             subTitle: "You have successfully paid for ${selectedPlan.value!.serviceName} on card $smartCard",
//           ),
//         );
//         return true;
//       } else {
//         showCustomToast('Transaction failed. Please try again.');
//         return false;
//       }
//     } catch (e) {
//       debugPrint('Cable purchase error: $e');
//       showCustomToast('Transaction failed. Please try again.');
//       return false;
//     } finally {
//       stopLoader();
//     }
//   }

//   void refresh() {
//     notifyListeners();
//   }

//   @override
//   void dispose() {
//     phoneNumberController.dispose();
//     scheduleType.dispose();
//     cableProviders.dispose();
//     selectedProvider.dispose();
//     cablePlans.dispose();
//     selectedPlan.dispose();
//     isLoadingPlans.dispose();
//     schedulePayment.dispose();
//     super.dispose();
//   }
// }

import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/enum/eSchedule.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/web-services/bill-services.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

/// Simplified Cable ViewModel - UI state only, data handled by BillsService
class PayCableViewModel extends BaseViewModel {
  final BillsService billsService = BillsService();
  final FinanceViewModel financeVM = getIt<FinanceViewModel>();

  // Controllers
  final TextEditingController phoneNumberController = TextEditingController();

  // UI State
  String? smartCard;
  String? beneficiaryName;
  num amount = 0;

  // Schedule payment state
  final ValueNotifier<EScheduleType?> scheduleType =
      ValueNotifier(EScheduleType.month);
  final ValueNotifier<bool> schedulePayment = ValueNotifier(false);

  // Providers and Plans
  final ValueNotifier<List<BillService>> cableProviders = ValueNotifier([]);
  final ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);
  final ValueNotifier<List<CablePlan>> cablePlans = ValueNotifier([]);
  final ValueNotifier<CablePlan?> selectedPlan = ValueNotifier(null);
  final ValueNotifier<bool> isLoadingPlans = ValueNotifier(false);

  // Validation
  bool get hasSmartCardNo =>
      smartCard.isNotNullNorEmpty && smartCard!.length > 8;
  bool get hasCableProvider => selectedProvider.value != null;
  bool get hasCablePlan => selectedPlan.value != null;

  bool get isValidInputs {
    final hasBasicRequirements =
        hasSmartCardNo && hasCableProvider && hasCablePlan;

    if (!schedulePayment.value) {
      return hasBasicRequirements;
    }

    // For scheduled payments, also validate schedule type
    return hasBasicRequirements && scheduleType.value != null;
  }

  /// Initialize - load cable providers
  Future<void> init() async {
    try {
      final providers = await billsService.getCableProviders();
      cableProviders.value = providers;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading cable providers: $e');
      showCustomToast('Failed to load cable providers');
    }
  }

  /// Select provider and load plans
  // Future<void> selectProvider(BillService provider) async {
  //   selectedProvider.value = provider;
  //   selectedPlan.value = null;
  //   amount = 0;
  //   cablePlans.value = [];

  //   notifyListeners();
  //   await loadCablePlans(provider.code ?? '');
  // }

  Future<void> selectProvider(BillService provider) async {
    selectedProvider.value = provider;
    selectedPlan.value = null;
    amount = 0;
    cablePlans.value = [];

    debugPrint(
        'Provider selected: ${provider.displayName}, Code: ${provider.code}'); // Add this debug line

    notifyListeners();
    await loadCablePlans(provider.code ?? '');
  }

  /// Load cable plans for selected provider
  Future<void> loadCablePlans(String providerId) async {
    if (providerId.isEmpty) return;

    isLoadingPlans.value = true;
    notifyListeners();

    try {
      final plans = await billsService.getCablePlans(providerId);
      cablePlans.value = plans;

      if (plans.isEmpty) {
        showCustomToast('No cable plans available for this provider');
      }
    } catch (e) {
      debugPrint('Error loading cable plans: $e');
      showCustomToast('Failed to load cable plans');
    } finally {
      isLoadingPlans.value = false;
      notifyListeners();
    }
  }

  /// Select cable plan
  void selectPlan(CablePlan plan) {
    selectedPlan.value = plan;
    amount = plan.servicePrice;
    notifyListeners();
  }

  // Input setters
  void setSmartCardNo(String? p, {bool useController = false}) {
    smartCard = p?.trim();
    if (useController && smartCard != null) {
      phoneNumberController.text = smartCard!;
    }
    notifyListeners();
  }

  void setBeneficiaryName(String v) {
    beneficiaryName = v.trim();
    notifyListeners();
  }

  void setSchedule(EScheduleType v) {
    scheduleType.value = v;
    notifyListeners();
  }

  /// Save current form data (called by UI before navigation)
  void save() {
    smartCard = phoneNumberController.text;
    debugPrint(
        '💾 Saved cable data: SmartCard=$smartCard, Provider=${selectedProvider.value?.name}, Plan=${selectedPlan.value?.serviceName}');
  }

  /// Load previous data (called by review page)
  void loadPrevious() {
    phoneNumberController.text = smartCard ?? '';
    debugPrint(
        '📥 Loaded previous cable data: SmartCard=$smartCard, Amount=$amount');
  }

  /// Validate balance
  Future<bool> hasSufficientBalance() async {
    await financeVM.getWalletBalance();
    final currentBalance = financeVM.getAvailableBalance();
    final requiredAmount = selectedPlan.value?.servicePrice ?? amount;

    if (requiredAmount <= currentBalance) {
      return true;
    } else {
      showCustomToast('Insufficient balance for this transaction');
      return false;
    }
  }

  /// Purchase cable subscription
  Future<bool> purchaseCable() async {
    // Validation
    if (!isValidInputs) {
      showCustomToast('Please complete all required fields');
      return false;
    }

    if (!await hasSufficientBalance()) {
      return false;
    }

    dropKeyboard();
    // startLoader();

    try {
      final userId = await getIt<AuthenticationRepository>().getUserId();
      if (selectedProvider.value == null ||
          selectedProvider.value!.code == null ||
          selectedProvider.value!.code!.isEmpty) {
        showCustomToast('Please select a provider');
        return false;
      }

      final request = CablePurchaseRequest(
        providerId: selectedProvider.value!.code!,
        smartCardNumber: smartCard!,
        cablePlanId: selectedPlan.value!.code,
        transactionPin: userService.transactionPin!,
        userid: userId ?? '',
        amount: selectedPlan.value!.servicePrice,
      );

      final success = await billsService.purchaseCable(request);

      if (success) {
        // Refresh wallet balance in background
        financeVM.getWalletBalance();

        // TODO: Handle scheduled payment if enabled
        if (schedulePayment.value) {
          // Implement scheduled payment logic here
          debugPrint(
              'Schedule payment requested for ${scheduleType.value?.name}');
        }

        await navigationService.navigateToReplace(
          Routes.transactionSuccessPageRoute,
          argument: SuccessData(
            amount: 'NGN ${selectedPlan.value!.servicePrice.toString()}',
            title: "Cable Payment Successful",
            transType: "Cable Subscription",
            recipient: smartCard!,
            subTitle:
                "You have successfully paid for ${selectedPlan.value!.serviceName} on card $smartCard",
          ),
        );
        return true;
      } else {
        showCustomToast('Transaction failed. Please try again.');
        return false;
      }
    } catch (e) {
      debugPrint('Cable purchase error: $e');
      showCustomToast('Transaction failed. Please try again.');
      return false;
    } finally {
      stopLoader();
    }
  }

  void refresh() {
    notifyListeners();
  }

  @override
  void dispose() {
    phoneNumberController.dispose();
    scheduleType.dispose();
    cableProviders.dispose();
    selectedProvider.dispose();
    cablePlans.dispose();
    selectedPlan.dispose();
    isLoadingPlans.dispose();
    schedulePayment.dispose();
    super.dispose();
  }
}
