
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

class BuyElectricityViewModel extends BaseViewModel {
  final BillsService billsService = BillsService();
  final FinanceViewModel financeVM = getIt<FinanceViewModel>();
  final bills = getIt<BillsRepository>(); 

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