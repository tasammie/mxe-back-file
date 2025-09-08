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
      ValueNotifier(true); 
  ValueNotifier<double> walletBalanceNGN =
      ValueNotifier(0.0); 
  ValueNotifier<List<Map<String, dynamic>>> recentActivities =
      ValueNotifier([]); 

  TextEditingController amountController =
      TextEditingController(); 

  bool _isInitialized = false;
  DateTime? _lastRefresh;

  init() async {
    try {
      show.value =
          userService.userCredentials.value.displayWalletBalance ?? true;

      loadCachedData();

      notifyListeners();

      if (shouldRefreshData()) {
        refreshDataInBackground();
        _isInitialized = true;
        _lastRefresh = DateTime.now();
      } else {
      }
    } catch (e) {
    }
  }

  bool shouldRefreshData() {
    if (!_isInitialized) {
      return true;
    }

    if (_lastRefresh == null) {
      return true;
    }
    if (DateTime.now().difference(_lastRefresh!).inMinutes > 2) {
      return true;
    }

    // If we have no cached data
    if (walletBalanceNGN.value == 0.0 && recentActivities.value.isEmpty) {
      return true;
    }

    return false;
  }

  void loadCachedData() {
    debugPrint('📦 Loading cached data...');
    try {
      final cachedBalance = appCache.get('walletBalance');
      

      if (cachedBalance != null) {
        walletBalanceNGN.value = (cachedBalance as num).toDouble();
      } else {
      }

      // Load cached transaction history
      final cachedTransactions = appCache.getCachedTransactionHistory();
      if (cachedTransactions != null && cachedTransactions.isNotEmpty) {
        recentActivities.value = cachedTransactions;
     
      } else {
      }
    } catch (e) {
    }
  }

  Future<void> refreshDataInBackground() async {
    try {
      await Future.wait([
        getWalletBalance(),
        getTransactionHistory(),
      ], eagerError: false);

      // Update cache with fresh data
      appCache.set('walletBalance', walletBalanceNGN.value);

      if (recentActivities.value.isNotEmpty) {
        appCache.cacheTransactionHistory(recentActivities.value);
      }
    } catch (e) {
    }
  }

  // Keep original method name that UI expects
  Future<void> getWalletBalance() async {
  
    try {
      final response = await userApi.getUserDetails();
    
      if (response.success == true && response.data != null) {
        final rawBalance = response.data['walletBalance'];
      

        final newBalance = (rawBalance ?? 0.0).toDouble();

        // Only update and notify if balance changed
        if (walletBalanceNGN.value != newBalance) {
          final oldBalance = walletBalanceNGN.value;
          walletBalanceNGN.value = newBalance;
          notifyListeners();
        } else {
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
          notifyListeners();
        } else {
        }
      } else {
        debugPrint('❌ Transaction history API failed');
      }
    } catch (e) {
      debugPrint('❌ Error fetching transaction history: $e');
    }
  }

  Future<void> refreshData() async {
    try {
      await Future.wait([
        getWalletBalance(),
        getTransactionHistory(),
      ]);

      appCache.set('walletBalance', walletBalanceNGN.value);
      if (recentActivities.value.isNotEmpty) {
        appCache.cacheTransactionHistory(recentActivities.value);
      }
      _lastRefresh = DateTime.now();

      showCustomToast('Data refreshed');
    } catch (e) {
      debugPrint('❌ Manual refresh error: $e');
      showCustomToast('Failed to refresh data');
    }
  }

  double getAvailableBalance() {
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
