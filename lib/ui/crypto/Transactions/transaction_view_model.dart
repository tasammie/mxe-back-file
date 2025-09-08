// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/services/transactionservice.dart';
// import 'package:mxe_mobile/core/services/user.service.dart';
// import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
// import 'package:mxe_mobile/locator.dart';

// class TransactionViewModel extends BaseViewModel {
//   /// Services
//   final transactionService = getIt<TransactionService>();
//   final userService = getIt<UserService>();

//   /// UI State
//   int selectedTabIndex = 0; // 0: All, 1: Pending, 2: Completed

//   /// Public Getters - Transaction Data
//   List<Map<String, dynamic>> get allTransactions => transactionService.allTransactions;
//   List<Map<String, dynamic>> get pendingTransactions => transactionService.pendingTransactions;
//   List<Map<String, dynamic>> get completedTransactions => transactionService.completedTransactions;
//   List<Map<String, dynamic>> get rejectedTransactions => transactionService.rejectedTransactions;

//   /// Loading and Error States
//   bool get isLoadingTransactions => transactionService.isLoadingTransactions;
//   String get transactionError => transactionService.transactionError;

//   /// Transaction Counts
//   int get totalTransactionCount => transactionService.totalTransactionCount;
//   int get pendingCount => transactionService.pendingCount;
//   int get completedCount => transactionService.completedCount;
//   int get rejectedCount => transactionService.rejectedCount;

//   /// Data Availability
//   bool get hasTransactions => transactionService.hasTransactions;
//   bool get hasPendingTransactions => transactionService.hasPendingTransactions;
//   bool get hasCompletedTransactions => transactionService.hasCompletedTransactions;
//   bool get hasAnyTransactionHistory => transactionService.hasAnyTransactionHistory;

//   /// Initialize ViewModel
//   void init() {
//     // Listen to service changes
//     transactionService.addListener(notifyViewModelListeners);
    
//     // Load initial transaction data
//     loadInitialTransactions();
    
//     notifyListeners();
//   }

//   /// Load initial transaction data
//   Future<void> loadInitialTransactions() async {
//     try {
//       startLoader();
//       await transactionService.initializeTransactions();
//     } catch (e) {
//       debugPrint("⚠️ Transaction VM - Initial load error: $e");
//     } finally {
//       stopLoader();
//     }
//   }

//   /// Refresh transactions data
//   Future<void> refreshTransactions() async {
//     try {
//       startLoader();
//       await transactionService.refreshTransactions();
//     } catch (e) {
//       debugPrint("⚠️ Transaction VM - Refresh error: $e");
//     } finally {
//       stopLoader();
//     }
//   }

//   /// Handle tab selection
//   void onTabSelected(int tabIndex) {
//     selectedTabIndex = tabIndex;
//     notifyListeners();
//   }

//   /// Get transactions for current selected tab
//   List<Map<String, dynamic>> getCurrentTabTransactions() {
//     switch (selectedTabIndex) {
//       case 0:
//         return allTransactions;
//       case 1:
//         return pendingTransactions;
//       case 2:
//         return completedTransactions;
//       default:
//         return allTransactions;
//     }
//   }

//   /// Get count for current selected tab
//   int getCurrentTabCount() {
//     switch (selectedTabIndex) {
//       case 0:
//         return totalTransactionCount;
//       case 1:
//         return pendingCount;
//       case 2:
//         return completedCount;
//       default:
//         return totalTransactionCount;
//     }
//   }

//   /// Check if current tab has data
//   bool currentTabHasData() {
//     switch (selectedTabIndex) {
//       case 0:
//         return hasTransactions;
//       case 1:
//         return hasPendingTransactions;
//       case 2:
//         return hasCompletedTransactions;
//       default:
//         return hasTransactions;
//     }
//   }

//   /// Get transactions by status
//   List<Map<String, dynamic>> getTransactionsByStatus(String status) {
//     switch (status.toLowerCase()) {
//       case 'processing':
//       case 'pending':
//         return pendingTransactions;
//       case 'done':
//       case 'completed':
//         return completedTransactions;
//       case 'rejected':
//       case 'failed':
//         return rejectedTransactions;
//       default:
//         return allTransactions;
//     }
//   }

//   /// Search transactions across all data
//   List<Map<String, dynamic>> searchTransactions(String query) {
//     if (query.isEmpty) return getCurrentTabTransactions();
    
//     final lowerQuery = query.toLowerCase();
//     final transactions = getCurrentTabTransactions();
    
//     return transactions.where((transaction) {
//       final asset = transaction['asset']?.toString().toLowerCase() ?? '';
//       final amount = transaction['amountTotal']?.toString().toLowerCase() ?? '';
//       final rate = transaction['rate']?.toString().toLowerCase() ?? '';
//       final date = transaction['date']?.toString().toLowerCase() ?? '';
      
//       return asset.contains(lowerQuery) ||
//              amount.contains(lowerQuery) ||
//              rate.contains(lowerQuery) ||
//              date.contains(lowerQuery);
//     }).toList();
//   }

//   /// Get recent transactions (last N transactions)
//   List<Map<String, dynamic>> getRecentTransactions({int limit = 10}) {
//     return transactionService.getRecentTransactions(limit: limit);
//   }

//   /// Get transactions by date range
//   List<Map<String, dynamic>> getTransactionsByDateRange(DateTime start, DateTime end) {
//     return transactionService.getTransactionsByDateRange(start, end);
//   }

//   /// Get transactions by asset/currency
//   List<Map<String, dynamic>> getTransactionsByAsset(String asset) {
//     return transactionService.getTransactionsByAsset(asset);
//   }

//   /// Get transaction by ID
//   Map<String, dynamic>? getTransactionById(String transactionId) {
//     return transactionService.getTransactionById(transactionId);
//   }

//   /// Get transaction statistics for UI display
//   Map<String, dynamic> getTransactionStatistics() {
//     return transactionService.getTransactionStats();
//   }

//   /// Get tab title with count
//   String getTabTitle(int tabIndex) {
//     switch (tabIndex) {
//       case 0:
//         return hasTransactions ? "All ($totalTransactionCount)" : "All";
//       case 1:
//         return hasPendingTransactions ? "Pending ($pendingCount)" : "Pending";
//       case 2:
//         return hasCompletedTransactions ? "Completed ($completedCount)" : "Completed";
//       default:
//         return "All";
//     }
//   }

//   /// Get empty state message for current tab
//   String getEmptyStateMessage() {
//     switch (selectedTabIndex) {
//       case 0:
//         return "It's empty here.";
//       case 1:
//         return "No pending transactions.";
//       case 2:
//         return "No completed transactions.";
//       default:
//         return "No transactions found.";
//     }
//   }

//   /// Format transaction for UI display
//   Map<String, dynamic> formatTransactionForUI(Map<String, dynamic> transaction) {
//     return {
//       'id': transaction['id']?.toString() ?? '',
//       'asset': transaction['asset']?.toString() ?? 'Unknown',
//       'amount': transaction['amountTotal']?.toString() ?? '0',
//       'rate': transaction['rate']?.toString() ?? '0',
//       'date': transaction['date']?.toString() ?? '',
//       'status': transaction['status']?.toString() ?? 'unknown',
//       'formattedDate': formatTransactionDate(transaction['date']),
//       'statusColor': getStatusColor(transaction['status']?.toString()),
//       'statusIcon': getStatusIcon(transaction['status']?.toString()),
//     };
//   }

//   /// Format transaction date for display
//   String formatTransactionDate(dynamic date) {
//     if (date == null) return 'Unknown date';
    
//     try {
//       final dateTime = DateTime.parse(date.toString());
//       return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
//     } catch (e) {
//       return date.toString();
//     }
//   }

//   /// Get color for transaction status
//   Color getStatusColor(String? status) {
//     switch (status?.toLowerCase()) {
//       case 'done':
//       case 'completed':
//         return Colors.green;
//       case 'processing':
//       case 'pending':
//         return Colors.orange;
//       case 'rejected':
//       case 'failed':
//         return Colors.red;
//       default:
//         return Colors.grey;
//     }
//   }

//   /// Get icon for transaction status
//   IconData getStatusIcon(String? status) {
//     switch (status?.toLowerCase()) {
//       case 'done':
//       case 'completed':
//         return Icons.check_circle;
//       case 'processing':
//       case 'pending':
//         return Icons.access_time;
//       case 'rejected':
//       case 'failed':
//         return Icons.error;
//       default:
//         return Icons.help_outline;
//     }
//   }

//   /// Check if transactions need refresh (for pull-to-refresh)
//   bool shouldRefreshTransactions() {
//     // Refresh if no data or if last refresh was more than 5 minutes ago
//     return !hasAnyTransactionHistory || isDataStale();
//   }

//   /// Check if data is stale (simple implementation)
//   bool isDataStale() {
//     // This would ideally check timestamp of last fetch
//     // For now, return false (implement based on your needs)
//     return false;
//   }

//   /// Handle transaction item tap
//   void onTransactionTapped(Map<String, dynamic> transaction) {
//     // Handle transaction details navigation
//     // This would typically navigate to a transaction details page
//     debugPrint("🔍 Transaction tapped: ${transaction['id']}");
//   }

//   /// Get summary for dashboard/overview
//   Map<String, dynamic> getTransactionSummary() {
//     return {
//       'total_transactions': totalTransactionCount,
//       'pending_count': pendingCount,
//       'completed_count': completedCount,
//       'rejected_count': rejectedCount,
//       'has_any_transactions': hasAnyTransactionHistory,
//       'recent_transactions': getRecentTransactions(limit: 3),
//       'is_loading': isLoadingTransactions,
//       'error_message': transactionError,
//     };
//   }

//   /// Force refresh with user feedback
//   Future<void> forceRefreshWithFeedback() async {
//     try {
//       // Show loading state
//       notifyListeners();
      
//       await refreshTransactions();
      
//       // Could show success message here if needed
//       debugPrint("✅ Transactions refreshed successfully");
      
//     } catch (e) {
//       debugPrint("❌ Force refresh failed: $e");
//       // Could show error message to user here
//     }
//   }

//   /// Filter transactions by amount range
//   List<Map<String, dynamic>> filterTransactionsByAmount(double minAmount, double maxAmount) {
//     return getCurrentTabTransactions().where((transaction) {
//       final amountStr = transaction['amountTotal']?.toString() ?? '0';
//       final amount = double.tryParse(amountStr) ?? 0.0;
//       return amount >= minAmount && amount <= maxAmount;
//     }).toList();
//   }

//   /// Get unique assets from transactions
//   List<String> getUniqueAssets() {
//     final assets = <String>{};
    
//     for (final transaction in allTransactions) {
//       final asset = transaction['asset']?.toString();
//       if (asset != null && asset.isNotEmpty) {
//         assets.add(asset);
//       }
//     }
    
//     return assets.toList()..sort();
//   }

//   /// Get transactions grouped by asset
//   Map<String, List<Map<String, dynamic>>> getTransactionsGroupedByAsset() {
//     final grouped = <String, List<Map<String, dynamic>>>{};
    
//     for (final transaction in getCurrentTabTransactions()) {
//       final asset = transaction['asset']?.toString() ?? 'Unknown';
      
//       if (!grouped.containsKey(asset)) {
//         grouped[asset] = [];
//       }
      
//       grouped[asset]!.add(transaction);
//     }
    
//     return grouped;
//   }

//   /// Calculate total transaction volume
//   double calculateTotalVolume() {
//     double total = 0.0;
    
//     for (final transaction in allTransactions) {
//       final amountStr = transaction['amountTotal']?.toString() ?? '0';
//       final amount = double.tryParse(amountStr) ?? 0.0;
//       total += amount;
//     }
    
//     return total;
//   }

//   /// Get transaction trends (basic implementation)
//   Map<String, dynamic> getTransactionTrends() {
//     final now = DateTime.now();
//     final lastWeek = now.subtract(const Duration(days: 7));
//     final lastMonth = now.subtract(const Duration(days: 30));
    
//     final recentTransactions = getTransactionsByDateRange(lastWeek, now);
//     final monthlyTransactions = getTransactionsByDateRange(lastMonth, now);
    
//     return {
//       'weekly_count': recentTransactions.length,
//       'monthly_count': monthlyTransactions.length,
//       'weekly_volume': calculateVolumeForTransactions(recentTransactions),
//       'monthly_volume': calculateVolumeForTransactions(monthlyTransactions),
//       'trend_direction': recentTransactions.length > (monthlyTransactions.length / 4) ? 'up' : 'down',
//     };
//   }

//   /// Calculate volume for specific transaction list
//   double calculateVolumeForTransactions(List<Map<String, dynamic>> transactions) {
//     double total = 0.0;
    
//     for (final transaction in transactions) {
//       final amountStr = transaction['amountTotal']?.toString() ?? '0';
//       final amount = double.tryParse(amountStr) ?? 0.0;
//       total += amount;
//     }
    
//     return total;
//   }

//   /// Export transactions data (for reports)
//   List<Map<String, dynamic>> exportTransactionData() {
//     return getCurrentTabTransactions().map((transaction) => {
//       'ID': transaction['id']?.toString() ?? '',
//       'Asset': transaction['asset']?.toString() ?? '',
//       'Amount': transaction['amountTotal']?.toString() ?? '',
//       'Rate': transaction['rate']?.toString() ?? '',
//       'Date': transaction['date']?.toString() ?? '',
//       'Status': transaction['status']?.toString() ?? '',
//     }).toList();
//   }

//   /// Check if user can perform new transaction
//   bool canPerformNewTransaction() {
//     // Check if there are no critical pending transactions
//     final criticalPending = pendingTransactions.length;
//     return criticalPending < 5; // Arbitrary limit
//   }

//   /// Get next refresh recommendation
//   String getRefreshRecommendation() {
//     if (!hasAnyTransactionHistory) {
//       return "Pull down to load your transactions";
//     } else if (isDataStale()) {
//       return "Pull down to refresh";
//     } else {
//       return "Your transactions are up to date";
//     }
//   }

//   /// Listener method for service updates
//   void notifyViewModelListeners() {
//     notifyListeners();
//   }

//   /// Clear all transaction data
//   void clearAllData() {
//     transactionService.clearTransactionData();
//     selectedTabIndex = 0;
//     notifyListeners();
//   }

//   /// Handle error state display
//   bool hasErrorToDisplay() {
//     return transactionError.isNotEmpty;
//   }

//   /// Get user-friendly error message
//   String getUserFriendlyError() {
//     if (transactionError.isEmpty) return '';
    
//     // Return the error from transaction service (already user-friendly)
//     return transactionError;
//   }

//   /// Retry failed operations
//   Future<void> retryFailedOperation() async {
//     if (hasErrorToDisplay()) {
//       await refreshTransactions();
//     }
//   }

//   @override
//   void dispose() {
//     transactionService.removeListener(notifyViewModelListeners);
//     super.dispose();
//   }
// }

import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/services/transactionservice.dart';
import 'package:mxe_mobile/locator.dart';

class TransactionViewModel extends BaseViewModel {
  final transactionService = getIt<TransactionService>();

  // UI State
  int selectedTabIndex = 0;

  // Data Getters
  List<Map<String, dynamic>> get allTransactions => transactionService.allTransactions;
  List<Map<String, dynamic>> get pendingTransactions => transactionService.pendingTransactions;
  List<Map<String, dynamic>> get completedTransactions => transactionService.completedTransactions;

  // State Getters
  bool get isLoading => transactionService.isLoadingTransactions;
  String get errorMessage => transactionService.transactionError;
  bool get hasTransactions => transactionService.hasTransactions;

  // Initialize
  void init() {
    transactionService.addListener(notifyListeners);
    loadTransactions();
  }

  // Load transactions
  Future<void> loadTransactions() async {
    try {
      startLoader();
      await transactionService.initializeTransactions();
    } catch (e) {
      debugPrint("⚠️ Transaction load error: $e");
    } finally {
      stopLoader();
    }
  }

  // Refresh transactions
  Future<void> refreshTransactions() async {
    try {
      startLoader();
      await transactionService.refreshTransactions();
    } catch (e) {
      debugPrint("⚠️ Transaction refresh error: $e");
    } finally {
      stopLoader();
    }
  }

  // Tab selection
  void onTabSelected(int tabIndex) {
    selectedTabIndex = tabIndex;
    notifyListeners();
  }

  // Get current tab transactions
  List<Map<String, dynamic>> getCurrentTransactions() {
    switch (selectedTabIndex) {
      case 0: return allTransactions;
      case 1: return pendingTransactions;
      case 2: return completedTransactions;
      default: return allTransactions;
    }
  }

  // Get tab title
  String getTabTitle(int tabIndex) {
    switch (tabIndex) {
      case 0: return "All";
      case 1: return "Pending";
      case 2: return "Completed";
      default: return "All";
    }
  }

  // Get empty state message
  String getEmptyMessage() {
    switch (selectedTabIndex) {
      case 0: return "No transactions found";
      case 1: return "No pending transactions";
      case 2: return "No completed transactions";
      default: return "No transactions found";
    }
  }

  // Format transaction for display
  Map<String, String> formatTransaction(Map<String, dynamic> transaction) {
    return {
      'asset': transaction['asset']?.toString() ?? 'Unknown',
      'amount': transaction['amountTotal']?.toString() ?? '0',
      'date': _formatDate(transaction['date']),
      'status': transaction['status']?.toString() ?? 'unknown',
    };
  }

  // Format date
  String _formatDate(dynamic date) {
    if (date == null) return 'Unknown date';
    try {
      final dateTime = DateTime.parse(date.toString());
      return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
    } catch (e) {
      return date.toString();
    }
  }

  // Get status color
  Color getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed': case 'done': return Colors.green;
      case 'pending': case 'processing': return Colors.orange;
      case 'rejected': case 'failed': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  void dispose() {
    transactionService.removeListener(notifyListeners);
    super.dispose();
  }
}