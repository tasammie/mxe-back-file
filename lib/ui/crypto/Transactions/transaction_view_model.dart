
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