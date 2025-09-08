import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/services/user.service.dart';
import 'package:mxe_mobile/core/services/web-services/crypto-api-file.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';

class TransactionService extends ChangeNotifier {
  /// Services
  final cryptoMarketApi = getIt<CryptoMarketApiService>();
  final userService = getIt<UserService>();
  final userApiService = getIt<UserApiService>();

  /// Transaction Data
  List<Map<String, dynamic>> allTransactions = [];
  List<Map<String, dynamic>> pendingTransactions = [];
  List<Map<String, dynamic>> completedTransactions = [];
  List<Map<String, dynamic>> rejectedTransactions = [];

  /// Loading State
  bool isLoadingTransactions = false;
  String transactionError = '';

  /// Get transaction counts for UI display
  int get totalTransactionCount => allTransactions.length;
  int get pendingCount => pendingTransactions.length;
  int get completedCount => completedTransactions.length;
  int get rejectedCount => rejectedTransactions.length;

  /// Check if transactions are available
  bool get hasTransactions => allTransactions.isNotEmpty;
  bool get hasPendingTransactions => pendingTransactions.isNotEmpty;
  bool get hasCompletedTransactions => completedTransactions.isNotEmpty;

  /// Fetch user transactions with proper error handling
  Future<void> fetchUserTransactions(String userId) async {
    if (userId.isEmpty) {
      debugPrint("❌ No user ID provided for transaction fetch");
      return;
    }

    isLoadingTransactions = true;
    transactionError = '';
    notifyListeners();

    try {
      debugPrint("🔍 Fetching transactions for userId: $userId");

      final transactions = await cryptoMarketApi.fetchUserTransactions(userId);

      debugPrint("📦 Transactions received: ${transactions.length}");

      allTransactions = transactions;
      categorizeTransactions();

      debugPrint("⏳ Processing: $pendingCount");
      debugPrint("✅ Done: $completedCount");
      debugPrint("❌ Rejected: $rejectedCount");

      if (transactions.isNotEmpty) {
        final statusValues = transactions.map((t) => t['status']).toSet();
        debugPrint("🏷️ Status values found: $statusValues");
      }
    } catch (e) {
      transactionError = handleTransactionError(e);
      debugPrint("⚠️ Transaction fetch error: $e");

      // Clear data on error
      clearTransactionData();
    } finally {
      isLoadingTransactions = false;
      notifyListeners();
    }
  }

  /// Categorize transactions by status
  void categorizeTransactions() {
    pendingTransactions = allTransactions
        .where((t) => t['status']?.toString().toLowerCase() == 'processing')
        .toList();

    completedTransactions = allTransactions
        .where((t) => t['status']?.toString().toLowerCase() == 'done')
        .toList();

    rejectedTransactions = allTransactions
        .where((t) => t['status']?.toString().toLowerCase() == 'rejected')
        .toList();
  }

  /// Handle transaction errors with user-friendly messages
  String handleTransactionError(dynamic error) {
    final errorString = error.toString();

    if (errorString.contains('400') ||
        errorString.contains('Failed to fetch user withdrawals')) {
      return "Crypto transaction service temporarily unavailable";
    } else if (errorString.contains('401') ||
        errorString.contains('unauthorized')) {
      return "Authentication expired. Please log in again";
    } else if (errorString.contains('timeout')) {
      return "Request timed out. Please check your connection";
    } else if (errorString.contains('network') ||
        errorString.contains('socket')) {
      return "Network error. Please check your internet connection";
    } else {
      return "Unable to load transactions. Please try again";
    }
  }

  /// Refresh transactions - used by SwapPage
  Future<void> refreshTransactions() async {
    try {
      final userId = userService.userCredentials.value.id;
      if (userId != null) {
        await fetchUserTransactions(userId);
      } else {
        transactionError = "User not authenticated";
        debugPrint("❌ No user ID available for refresh");
      }
    } catch (e) {
      transactionError = "Failed to refresh transactions";
      debugPrint("⚠️ Refresh error: $e");
    }
    notifyListeners();
  }

  /// Auto-initialize transactions for current user
  Future<void> initializeTransactions() async {
    try {
      final userId = userService.userCredentials.value.id;
      if (userId != null) {
        await fetchUserTransactions(userId);
      }
    } catch (e) {
      debugPrint("⚠️ Auto-initialization failed: $e");
    }
  }

  /// Filter transactions by date range
  List<Map<String, dynamic>> getTransactionsByDateRange(
      DateTime start, DateTime end) {
    return allTransactions.where((transaction) {
      try {
        final dateStr = transaction['date']?.toString() ??
            transaction['created_at']?.toString();
        if (dateStr == null) return false;

        final transactionDate = DateTime.parse(dateStr);
        return transactionDate.isAfter(start) && transactionDate.isBefore(end);
      } catch (e) {
        return false;
      }
    }).toList();
  }

  /// Get transactions by asset/currency
  List<Map<String, dynamic>> getTransactionsByAsset(String asset) {
    return allTransactions.where((transaction) {
      final transactionAsset = transaction['asset']?.toString().toLowerCase();
      return transactionAsset == asset.toLowerCase();
    }).toList();
  }

  /// Get transaction by ID
  Map<String, dynamic>? getTransactionById(String transactionId) {
    try {
      return allTransactions.firstWhere(
        (transaction) => transaction['id']?.toString() == transactionId,
      );
    } catch (e) {
      return null;
    }
  }

  /// Clear all transaction data
  void clearTransactionData() {
    allTransactions.clear();
    pendingTransactions.clear();
    completedTransactions.clear();
    rejectedTransactions.clear();
  }

  /// Get recent transactions (last N transactions)
  List<Map<String, dynamic>> getRecentTransactions({int limit = 10}) {
    if (allTransactions.isEmpty) return [];

    // Sort by date if available, otherwise return first N items
    try {
      final sortedTransactions =
          List<Map<String, dynamic>>.from(allTransactions);
      sortedTransactions.sort((a, b) {
        final dateA = a['date']?.toString() ?? a['created_at']?.toString();
        final dateB = b['date']?.toString() ?? b['created_at']?.toString();

        if (dateA == null || dateB == null) return 0;

        return DateTime.parse(dateB).compareTo(DateTime.parse(dateA));
      });

      return sortedTransactions.take(limit).toList();
    } catch (e) {
      return allTransactions.take(limit).toList();
    }
  }

  /// Check if user has any transactions
  bool get hasAnyTransactionHistory => allTransactions.isNotEmpty;

  /// Get transaction statistics
  Map<String, dynamic> getTransactionStats() {
    return {
      'total': totalTransactionCount,
      'pending': pendingCount,
      'completed': completedCount,
      'rejected': rejectedCount,
      'hasData': hasTransactions,
    };
  }

  @override
  void dispose() {
    clearTransactionData();
    super.dispose();
  }
}
