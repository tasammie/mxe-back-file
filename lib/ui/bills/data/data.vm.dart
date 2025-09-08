

import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/bills-repository.dart';
import 'package:mxe_mobile/core/services/web-services/beneficiary-api.dart';
import 'package:mxe_mobile/core/services/web-services/bill-services.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

/// Simplified Data ViewModel - UI state only, data handled by BillsService
class BuyDataViewModel extends BaseViewModel {
  final BillsService billsService = BillsService();
  final beneficiaryApi = getIt<BeneficiaryApiService>();
  final FinanceViewModel financeVM = getIt<FinanceViewModel>();
  final bills =
      getIt<BillsRepository>(); // Add BillsRepository for data persistence

  // Controllers
  final TextEditingController phoneNumberController = TextEditingController();

  // UI State
  String? phone;
  String? beneficiaryName;
  num amount = 0;
  ValueNotifier<bool> saveBeneficiary = ValueNotifier(false);

  // Providers and Plans
  ValueNotifier<List<BillService>> dataProviders = ValueNotifier([]);
  ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);
  ValueNotifier<List<DataPlan>> dataPlans = ValueNotifier([]);
  ValueNotifier<DataPlan?> selectedPlan = ValueNotifier(null);
  ValueNotifier<bool> isLoadingPlans = ValueNotifier(false);

  // Validation
  bool get isValidInputs =>
      phone?.length == 11 &&
      selectedProvider.value != null &&
      selectedPlan.value != null;

  /// Initialize - load providers
  Future<void> init() async {
    try {
      // Initialize finance data FIRST to ensure balance is loaded
      debugPrint('🏦 Initializing FinanceViewModel for Data...');
      await financeVM.init();

      final providers =
          await billsService.getAirtimeProviders(); // Same providers for data
      dataProviders.value = providers;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading data providers: $e');
      showCustomToast('Failed to load network providers');
    }
  }

  /// Select provider and load plans
  Future<void> selectProvider(BillService provider) async {
    selectedProvider.value = provider;
    selectedPlan.value = null;
    amount = 0;
    dataPlans.value = [];

    notifyListeners();
    await loadDataPlans(provider.code ?? '');
  }

  // Add this helper function to your BuyDataViewModel:
  String formatPhoneNumber(dynamic phoneNumber) {
    String phone = phoneNumber.toString();

    // If it's 10 digits, add leading zero
    if (phone.length == 10 && !phone.startsWith('0')) {
      phone = '0$phone';
    }

    return phone;
  }

  /// Load data plans for selected provider
  Future<void> loadDataPlans(String providerId) async {
    if (providerId.isEmpty) return;

    isLoadingPlans.value = true;
    notifyListeners();

    try {
      final plans = await billsService.getDataPlans(providerId);
      dataPlans.value = plans;

      if (plans.isEmpty) {
        showCustomToast('No data plans available for this provider');
      }
    } catch (e) {
      debugPrint('Error loading data plans: $e');
      showCustomToast('Failed to load data plans');
    } finally {
      isLoadingPlans.value = false;
      notifyListeners();
    }
  }

  /// Select data plan
  void selectPlan(DataPlan plan) {
    selectedPlan.value = plan;
    amount = plan.servicePrice;
    notifyListeners();
  }

  // Input setters
  // void setPhone(String? p, {bool useController = false}) {
  //   phone = p?.trim();
  //   if (useController && phone != null) {
  //     phoneNumberController.text = phone!;
  //   }
  //   notifyListeners();
  // }

  // In your BuyDataViewModel, enhance the setPhone method:
// void setPhone(String? p, {bool useController = false, String? providerCode}) {
//   phone = p?.trim();
//   if (useController && phone != null) {
//     phoneNumberController.text = phone!;
//   }

//   // 🎯 NEW: Auto-select provider if provided
//   if (providerCode != null && dataProviders.value.isNotEmpty) {
//     final matchingProvider = dataProviders.value.firstWhere(
//       (provider) => provider.code == providerCode,
//       orElse: () => dataProviders.value.first, // Fallback to first provider
//     );

//     selectProvider(matchingProvider);
//     debugPrint('🎯 Auto-selected provider: ${matchingProvider.displayName} for phone: $phone');
//   }

//   notifyListeners();
// }

  void setPhone(String? p, {bool useController = false, String? providerCode}) {
    // Format the phone number to ensure it has 11 digits with leading zero
    phone = p != null ? formatPhoneNumber(p) : null;

    if (useController && phone != null) {
      phoneNumberController.text = phone!;
    }

    // Auto-select provider if provided
    if (providerCode != null && dataProviders.value.isNotEmpty) {
      final matchingProvider = dataProviders.value.firstWhere(
        (provider) => provider.code == providerCode,
        orElse: () => dataProviders.value.first,
      );

      selectProvider(matchingProvider);
      debugPrint(
          '🎯 Auto-selected provider: ${matchingProvider.displayName} for phone: $phone');
    }

    notifyListeners();
  }

  void setBeneficiaryName(String v) {
    beneficiaryName = v.trim();
    notifyListeners();
  }

  /// Save current form data (called by UI before navigation)
  void save() {
    // Save to BillsRepository for persistence across pages
    bills.phone = phoneNumberController.text;
    bills.amount = amount;
    bills.selectedDataProvider =
        selectedProvider.value; // Match your repository property name
    bills.selectedDataPlan = selectedPlan.value;
    bills.beneficiaryName = beneficiaryName;
    bills.saveBeneficiary = saveBeneficiary.value;

    debugPrint(
        '💾 Saved data to repository: Phone=${bills.phone}, Provider=${selectedProvider.value?.name}, Plan=${selectedPlan.value?.serviceName}');
  }

  /// Load previous data (called by review page)
  void loadPrevious() {
    // Restore data from BillsRepository
    phone = bills.phone;
    amount = bills.amount;
    selectedProvider.value =
        bills.selectedDataProvider; // Match your repository property name
    selectedPlan.value = bills.selectedDataPlan;
    beneficiaryName = bills.beneficiaryName;
    saveBeneficiary.value = bills.saveBeneficiary ?? false;

    // Update controllers
    phoneNumberController.text = phone ?? '';

    debugPrint(
        '📥 Loaded previous data from repository: Phone=$phone, Amount=$amount, Plan=${selectedPlan.value?.serviceName}');
    notifyListeners();
  }

  /// Validate balance
  Future<bool> hasSufficientBalance() async {
    await financeVM.getWalletBalance();
    final currentBalance = financeVM.walletBalanceNGN.value;
    final requiredAmount = selectedPlan.value?.servicePrice ?? amount;

    debugPrint(
        '🔍 DATA BALANCE CHECK: Required=$requiredAmount, Available=$currentBalance');

    if (requiredAmount <= currentBalance) {
      return true;
    } else {
      showCustomToast('Insufficient balance for this transaction');
      return false;
    }
  }

  // Add this method to save data beneficiary
  Future<void> saveDataBeneficiary() async {
    if (beneficiaryName == null || beneficiaryName!.isEmpty) {
      debugPrint('❌ No beneficiary name provided');
      return;
    }

    try {
      debugPrint('💾 Saving data beneficiary: $beneficiaryName for $phone');

      final userId = await getIt<AuthenticationRepository>().getUserId();

      final request = AirtimeAndDataBeneficiary(
        userId: userId,
        name: beneficiaryName,
        provider:
            selectedProvider.value?.displayName ?? selectedProvider.value?.name,
        phoneNumber: phone,
      );

      final response =
          await beneficiaryApi.saveAirtimeAndDataBeneficiary(request: request);

      if (response.success ?? false) {
        debugPrint('✅ Beneficiary saved successfully');
        showCustomToast("Beneficiary Added", success: true);
      } else {
        debugPrint('❌ Failed to save beneficiary: ${response.message}');
        showCustomToast(response.message ?? 'Failed to save beneficiary');
      }
    } catch (e) {
      debugPrint('❌ Error saving beneficiary: $e');
      showCustomToast('Failed to save beneficiary');
    }
  }

  /// Purchase data
  Future<bool> purchaseData() async {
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
    if (saveBeneficiary.value && beneficiaryName != null) {
      await saveDataBeneficiary();
    }
    try {
      final userId = await getIt<AuthenticationRepository>().getUserId();

      final request = DataPurchaseRequest(
        phoneNumber: phone!,
        providerId: selectedProvider.value!.code!,
        dataPlanId: selectedPlan.value!.serviceId,
        transactionPin: userService.transactionPin!,
        userid: userId ?? '',
      );

      final success = await billsService.purchaseData(request);

      if (success) {
        // Refresh wallet balance in background
        financeVM.getWalletBalance();

        await navigationService.navigateToReplace(
          Routes.transactionSuccessPageRoute,
          argument: SuccessData(
            amount: "NGN ${selectedPlan.value!.servicePrice.toString()}",
            title: "Data Purchase Successful",
            transType: "Data Bundle",
            recipient: phone!,
            subTitle:
                "You have successfully purchased ${selectedPlan.value!.serviceName} for $phone",
          ),
        );
        return true;
      } else {
        showCustomToast('Transaction failed. Please try again.');
        return false;
      }
    } catch (e) {
      debugPrint('Data purchase error: $e');
      showCustomToast('Transaction failed. Please try again.');
      return false;
      // } finally {
      //   stopLoader();
    }
  }

  @override
  void dispose() {
    phoneNumberController.dispose();
    saveBeneficiary.dispose();
    dataProviders.dispose();
    selectedProvider.dispose();
    dataPlans.dispose();
    selectedPlan.dispose();
    isLoadingPlans.dispose();
    super.dispose();
  }
}
