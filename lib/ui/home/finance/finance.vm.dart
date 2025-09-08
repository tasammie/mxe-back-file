import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class FinanceViewModel extends BaseViewModel {
  // Dependencies - keeping original pattern
  final userApi = getIt<UserApiService>();
  final transactionsApi = getIt<TransactionsApiService>();

  // UI State - matching your existing UI variable names
  ValueNotifier<bool> show =
      ValueNotifier(true); // Keep original name for balance visibility
  ValueNotifier<double> walletBalanceNGN =
      ValueNotifier(0.0); // Keep original name
  ValueNotifier<List<Map<String, dynamic>>> recentActivities =
      ValueNotifier([]); // Keep original name

  TextEditingController amountController =
      TextEditingController(); // Keep for compatibility

  // Track initialization to prevent multiple API calls
  bool _isInitialized = false;
  DateTime? _lastRefresh;

  // Initialize with cached data first, then refresh in background
  init() async {
    debugPrint('🏦 FinanceViewModel INIT started');
    // Keep original method signature
    try {
      // 1. Set balance visibility from user preferences
      show.value =
          userService.userCredentials.value.displayWalletBalance ?? true;
      debugPrint('👁️ Balance visibility: ${show.value}');

      // 2. Load cached data instantly (always show cached data immediately)
      loadCachedData();

      // 3. Update UI immediately
      notifyListeners();

      // 4. Only refresh in background if needed
      if (shouldRefreshData()) {
        debugPrint('🔄 Should refresh data: TRUE');
        refreshDataInBackground();
        _isInitialized = true;
        _lastRefresh = DateTime.now();
      } else {
        debugPrint('🔄 Should refresh data: FALSE');
      }
    } catch (e) {
      debugPrint('❌ Finance init error: $e');
    }
  }

  // Check if we should refresh data (prevent excessive API calls)
  bool shouldRefreshData() {
    // First time initialization
    if (!_isInitialized) {
      debugPrint('🔄 Refresh reason: First time initialization');
      return true;
    }

    // If last refresh was more than 2 minutes ago
    if (_lastRefresh == null) {
      debugPrint('🔄 Refresh reason: No previous refresh');
      return true;
    }
    if (DateTime.now().difference(_lastRefresh!).inMinutes > 2) {
      debugPrint('🔄 Refresh reason: Last refresh > 2 minutes ago');
      return true;
    }

    // If we have no cached data
    if (walletBalanceNGN.value == 0.0 && recentActivities.value.isEmpty) {
      debugPrint('🔄 Refresh reason: No cached data available');
      return true;
    }

    return false;
  }

  // Load cached data instantly (no async)
  void loadCachedData() {
    debugPrint('📦 Loading cached data...');
    try {
      // Load cached wallet balance
      final cachedBalance = appCache.get('walletBalance');
      debugPrint(
          '💰 Raw cached balance: $cachedBalance (type: ${cachedBalance.runtimeType})');

      if (cachedBalance != null) {
        walletBalanceNGN.value = (cachedBalance as num).toDouble();
        debugPrint('💰 Loaded cached balance: ${walletBalanceNGN.value}');
      } else {
        debugPrint('💰 No cached balance found');
      }

      // Load cached transaction history
      final cachedTransactions = appCache.getCachedTransactionHistory();
      if (cachedTransactions != null && cachedTransactions.isNotEmpty) {
        recentActivities.value = cachedTransactions;
        debugPrint(
            '📋 Loaded ${cachedTransactions.length} cached transactions');
      } else {
        debugPrint('📋 No cached transactions found');
      }
    } catch (e) {
      debugPrint('❌ Error loading cached data: $e');
    }
  }

  // Background refresh (no UI loader)
  Future<void> refreshDataInBackground() async {
    debugPrint('🔄 Background refresh started...');
    try {
      // Fetch both wallet balance and transactions in parallel
      await Future.wait([
        getWalletBalance(),
        getTransactionHistory(),
      ], eagerError: false);

      // Update cache with fresh data
      appCache.set('walletBalance', walletBalanceNGN.value);
      debugPrint('💾 Cached new balance: ${walletBalanceNGN.value}');

      if (recentActivities.value.isNotEmpty) {
        appCache.cacheTransactionHistory(recentActivities.value);
        debugPrint('💾 Cached ${recentActivities.value.length} transactions');
      }
    } catch (e) {
      debugPrint('❌ Background refresh error: $e');
      // Silent failure - don't show error to user for background operations
    }
  }

  // Keep original method name that UI expects
  Future<void> getWalletBalance() async {
    debugPrint('💳 Fetching wallet balance from API...');
    try {
      final response = await userApi.getUserDetails();
      debugPrint('🌐 API Response success: ${response.success}');
      debugPrint('🌐 API Response data: ${response.data}');

      if (response.success == true && response.data != null) {
        final rawBalance = response.data['walletBalance'];
        debugPrint(
            '💰 Raw API balance: $rawBalance (type: ${rawBalance.runtimeType})');

        final newBalance = (rawBalance ?? 0.0).toDouble();
        debugPrint('💰 Parsed balance: $newBalance');

        // Only update and notify if balance changed
        if (walletBalanceNGN.value != newBalance) {
          final oldBalance = walletBalanceNGN.value;
          walletBalanceNGN.value = newBalance;
          debugPrint('💰 Balance updated: $oldBalance → $newBalance');
          notifyListeners();
        } else {
          debugPrint('💰 Balance unchanged: $newBalance');
        }
      } else {
        debugPrint('❌ API response failed or no data');
      }
    } catch (e) {
      debugPrint('❌ Error fetching wallet balance: $e');
      showCustomToast('Failed to load wallet balance');
    }
  }

  // Keep original method name that UI expects
  Future<void> getTransactionHistory() async {
    debugPrint('📋 Fetching transaction history...');
    try {
      final response = await transactionsApi.getTransactionHistory();

      if (response.isSuccess && response.data != null) {
        List<Map<String, dynamic>> transactions = [];

        // Parse response data
        if (response.data is List) {
          transactions = List<Map<String, dynamic>>.from(response.data);
        } else if (response.data is Map &&
            response.data['transactions'] != null) {
          transactions =
              List<Map<String, dynamic>>.from(response.data['transactions']);
        }

        // Only update if we have new data
        if (transactions.isNotEmpty) {
          recentActivities.value = transactions;
          debugPrint('📋 Loaded ${transactions.length} transactions');
          notifyListeners();
        } else {
          debugPrint('📋 No transactions found');
        }
      } else {
        debugPrint('❌ Transaction history API failed');
      }
    } catch (e) {
      debugPrint('❌ Error fetching transaction history: $e');
    }
  }

  // Keep original method name that UI expects for pull-to-refresh
  Future<void> refreshData() async {
    debugPrint('🔄 Manual refresh triggered...');
    try {
      await Future.wait([
        getWalletBalance(),
        getTransactionHistory(),
      ]);

      // Update cache and refresh timestamp
      appCache.set('walletBalance', walletBalanceNGN.value);
      if (recentActivities.value.isNotEmpty) {
        appCache.cacheTransactionHistory(recentActivities.value);
      }
      _lastRefresh = DateTime.now();

      showCustomToast('Data refreshed');
      debugPrint('✅ Manual refresh completed');
    } catch (e) {
      debugPrint('❌ Manual refresh error: $e');
      showCustomToast('Failed to refresh data');
    }
  }

  // Keep original method name that UI might expect
  double getAvailableBalance() {
    debugPrint('💰 getAvailableBalance() called: ${walletBalanceNGN.value}');
    return walletBalanceNGN.value;
  }

  @override
  void dispose() {
    show.dispose();
    walletBalanceNGN.dispose();
    recentActivities.dispose();
    amountController.dispose();
    super.dispose();
  }
}
