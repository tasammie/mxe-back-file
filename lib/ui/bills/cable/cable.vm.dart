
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



  Future<void> selectProvider(BillService provider) async {
    selectedProvider.value = provider;
    selectedPlan.value = null;
    amount = 0;
    cablePlans.value = [];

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
