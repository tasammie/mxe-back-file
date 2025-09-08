

import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/model/request/request-funds-model.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/transfer-repository.dart';
import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/bills/bills-beneficiaries/bills-beneficiaries.ui.dart';
import 'package:mxe_mobile/utils/debounce.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

/// ViewModel for handling fund requests with improved architecture
class RequestViewModel extends BaseViewModel {
  // Constants
  static const double minimumAmount = 50.0;
  static const int searchDebounceMs = 500;

  // Dependencies - injected via constructor for better testability
  final TransactionsApiService transactionApi;
  final TransferRepository transferRepo;
  final AuthenticationRepository authRepo;

  // Constructor with dependency injection
  RequestViewModel({
    TransactionsApiService? transactionApi,
    TransferRepository? transferRepo,
    AuthenticationRepository? authRepo,
  })  : transactionApi = transactionApi ?? getIt<TransactionsApiService>(),
        transferRepo = transferRepo ?? getIt<TransferRepository>(),
        authRepo = authRepo ?? getIt<AuthenticationRepository>();

  // State management with proper encapsulation
  String? narration;
  SingleBeneficiary? selectedBeneficiary;
  String? selectedBeneficiaryUserName;
  double amount = 0.0;

  bool get hasValidAmount => amount >= minimumAmount;

  // Controllers
  final TextEditingController amountController = TextEditingController();

  // Search functionality
  String? currentSearchQuery;
  final ValueNotifier<List<String>> searchResults = ValueNotifier([]);
  final ValueNotifier<List<SingleBeneficiary>> beneficiaries =
      ValueNotifier([]);

  // Loading states
  bool isSearching = false;

  @override
  void dispose() {
    amountController.dispose();
    searchResults.dispose();
    beneficiaries.dispose();
    super.dispose();
  }

  /// Initialize the view model with saved data
  Future<void> initialize() async {
    await loadSavedBeneficiary();
    await loadBeneficiaries();
  }

  /// Load beneficiaries from API or repository
  Future<void> loadBeneficiaries() async {
    try {
      // Replace this with actual API call to fetch beneficiaries
      // final beneficiaryList = await transactionApi.getBeneficiaries();
      // beneficiaries.value = beneficiaryList;

      // For now, load from repository or initialize empty
      beneficiaries.value = [];
    } catch (error) {
      debugPrint('Error loading beneficiaries: $error');
      beneficiaries.value = [];
    }
  }

  /// Set the amount with proper validation and formatting
  void setAmount(String value) {
    final parsedAmount = double.tryParse(value.replaceAll(',', '')) ?? 0.0;
    amount = parsedAmount;

    // Format and update controller
    if (parsedAmount > 0) {
      final formatted = formatPrice(parsedAmount.toString())
          .substring(1)
          .replaceAll('.00', '');
      amountController.text = formatted;
    }

    notifyListeners();
  }

  /// Set narration with validation
  void setNarration(String value) {
    if (value.isNotNullNorEmpty) {
      narration = value.trim();
      notifyListeners();
    }
  }

  /// Save selected beneficiary to repository
  void saveBeneficiaryToRepo() {
    if (selectedBeneficiary != null) {
      transferRepo.requestBeneficiary = selectedBeneficiary;
    }
    if (selectedBeneficiaryUserName != null) {
      transferRepo.requestBeneficiaryUserName = selectedBeneficiaryUserName;
    }
  }

  /// Load saved beneficiary from repository
  Future<void> loadSavedBeneficiary() async {
    selectedBeneficiary = transferRepo.requestBeneficiary;
    selectedBeneficiaryUserName =
        transferRepo.requestBeneficiaryUserName ?? "Unknown user";
    notifyListeners();
  }

  /// Search for beneficiaries locally
  void searchBeneficiariesLocally(String query) {
    if (query.isEmpty) {
      selectedBeneficiary = null;
      notifyListeners();
      return;
    }

    final normalizedQuery = query.toLowerCase().trim();

    for (final beneficiary in beneficiaries.value) {
      final matchesUserName =
          beneficiary.userName?.toLowerCase() == normalizedQuery;
      final matchesLastName =
          beneficiary.lName?.toLowerCase() == normalizedQuery;
      final matchesPhone = beneficiary.phone?.toLowerCase() == normalizedQuery;

      if (matchesUserName || matchesLastName || matchesPhone) {
        selectedBeneficiary = beneficiary;
        selectedBeneficiaryUserName = beneficiary.userName;
        saveBeneficiaryToRepo();
        notifyListeners();
        return;
      }
    }

    selectedBeneficiary = null;
    notifyListeners();
  }

  /// Search for usernames via API with debouncing
  void searchUsernames(String query) {
    if (query.isEmpty) {
      searchResults.value = [];
      return;
    }

    currentSearchQuery = query.trim();

    debounceThis(() async {
      // Only proceed if this is still the current search
      if (currentSearchQuery == query.trim()) {
        await performUsernameSearch(query.trim());
      }
    });
  }

  /// Perform the actual username search
  Future<void> performUsernameSearch(String query) async {
    if (query.isEmpty) return;

    isSearching = true;
    notifyListeners();

    try {
      final usernames = await transactionApi.searchUserName(name: query);

      // Only update if this is still the current search
      if (currentSearchQuery == query) {
        searchResults.value = List.from(usernames);
        debugPrint("🔍 Found ${usernames.length} usernames for '$query'");
      }
    } catch (error, stackTrace) {
      debugPrint('Username search error: $error');
      debugPrint('Stack trace: $stackTrace');

      if (currentSearchQuery == query) {
        searchResults.value = [];
        showErrorMessage('Failed to search usernames. Please try again.');
      }
    } finally {
      if (currentSearchQuery == query) {
        isSearching = false;
        notifyListeners();
      }
    }
  }

  /// Select a beneficiary from search results
  void selectBeneficiaryFromSearch(String username) {
    selectedBeneficiaryUserName = username;
    transferRepo.requestBeneficiaryUserName = username;

    // Clear search results
    searchResults.value = [];
    currentSearchQuery = null;

    notifyListeners();
  }

  /// Validate request before submission
  bool validateRequest() {
    if (!hasValidAmount) {
      showErrorMessage(
          'Amount must be at least ₦${minimumAmount.toStringAsFixed(0)}');
      return false;
    }

    if (selectedBeneficiaryUserName?.isEmpty ?? true) {
      showErrorMessage('Please select a beneficiary');
      return false;
    }

    return true;
  }

  /// Submit fund request with proper error handling
  Future<void> requestFunds() async {
    if (!validateRequest()) return;

    dropKeyboard();
    startLoader();

    try {
      final userId = await authRepo.getUserId();

      final request = RequestFunds(
        senderId: userId,
        amount: amount,
        receiverMxeTag: selectedBeneficiaryUserName!,
      );

      final response = await transactionApi.requestFunds(request: request);

      if (response.success == true) {
        await navigateToSuccessPage();
      } else {
        showErrorMessage(
            response.message ?? 'Request failed. Please try again.');
      }
    } catch (error, stackTrace) {
      debugPrint('Fund request error: $error');
      debugPrint('Stack trace: $stackTrace');
      showErrorMessage('Failed to process request. Please try again.');
    } finally {
      stopLoader();
    }
  }

  /// Navigate to success page with proper data
  Future<void> navigateToSuccessPage() async {
    final successData = SuccessData(
      amount: 'NGN ${amount.toStringAsFixed(2)}',
      rawAmount: amount.toString(),
      title: "Your Funds Request was Successful",
      transType: "Fund Request",
      recipient: selectedBeneficiaryUserName ?? "",
      subTitle:
          "You have successfully requested funds from $selectedBeneficiaryUserName",
    );

    await navigationService.navigateToReplace(
      Routes.transactionSuccessPageRoute,
      argument: successData,
    );
  }

  /// Show error message with consistent handling
  void showErrorMessage(String message) {
    showCustomToast(message.isNotEmpty ? message : genericErrorMessage);
  }

  /// Clear all form data
  void clearForm() {
    amount = 0.0;
    narration = null;
    selectedBeneficiary = null;
    selectedBeneficiaryUserName = null;
    searchResults.value = [];
    currentSearchQuery = null;
    amountController.clear();
    notifyListeners();
  }

  /// Refresh beneficiaries list
  Future<void> refreshBeneficiaries() async {
    await loadBeneficiaries();
    notifyListeners();
  }

  /// Check if form is valid for submission
  bool get isFormValid {
    return hasValidAmount && (selectedBeneficiaryUserName?.isNotEmpty ?? false);
  }

  /// Get formatted amount string
  String get formattedAmount {
    if (amount <= 0) return '';
    return 'NGN ${amount.toStringAsFixed(2)}';
  }
}
