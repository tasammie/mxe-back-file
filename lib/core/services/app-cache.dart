

// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:local_session_timeout/local_session_timeout.dart';
// import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
// import 'package:mxe_mobile/core/enum/status-enum.dart';
// import 'package:mxe_mobile/core/model/airtime-and-data-beneficiary-response.dart';
// import 'package:mxe_mobile/core/model/card-response.dart';
// import 'package:mxe_mobile/core/model/inflow-model.dart';
// import 'package:mxe_mobile/core/model/insights-model.dart';
// import 'package:mxe_mobile/core/model/on-device-auth-info.dart';
// import 'package:mxe_mobile/core/model/request/bills-request.dart';
// import 'package:mxe_mobile/locator.dart';
// import '../model/withdrawal-beneficiary-response.dart';

// final appCache = getIt<AppCache>();

// class AppCache extends ChangeNotifier {
//   // App State
//   int homePageIndex = 0;
//   int cryptoHomePageIndex = 0;
//   final sessionStateStream = StreamController<SessionState>.broadcast();
//   OnDeviceAuthInfo? cachedAuthInfo;

//   // Financial Data - Keep your existing structure
//   ValueNotifier<InflowAndOutflowModel?> inflowAndOutflow = ValueNotifier(null);
//   ValueNotifier<InsightsTimeLineEnum> insightTimeline =
//       ValueNotifier(InsightsTimeLineEnum.sevenDays);
//   TransferCurrency? insightCurrency;
//   ValueNotifier<InsightAndStatsModel> insightModel =
//       ValueNotifier(InsightAndStatsModel());
//   ValueNotifier<List<WithdrawalBeneficiary>> cacheWithdrawalBeneficiaries =
//       ValueNotifier([]);
//   ValueNotifier<List<AirtimeDataBeneficiaryResponse>> airtimeDataBeneficiary =
//       ValueNotifier([]);
//   ValueNotifier<List<BillService>> cachedBillServices = ValueNotifier([]);
//   ValueNotifier<String?> currentServiceId = ValueNotifier(null);

//   // Card Data
//   ValueNotifier<CardModel>? cardModel = ValueNotifier(CardModel());
//   ValueNotifier<bool> hasVirtualCard = ValueNotifier(false);
//   ValueNotifier<bool> isCardDataLoaded = ValueNotifier(false);
//   String? cachedCardId;

//   // 🚀 PRODUCTION: Cache with memory management
//   final Map<String, CacheEntry> dataStorage = {};
//   Timer? automaticCleanupTimer;

//   // 🚀 PRODUCTION: Cache limits to prevent memory issues
//   static const int maximumCacheSize = 100;
//   static const Duration shortTermCache = Duration(minutes: 2);
//   static const Duration mediumTermCache = Duration(minutes: 30);
//   static const Duration longTermCache = Duration(hours: 6);

//   // Getters
//   bool get hasCachedBillServices => cachedBillServices.value.isNotEmpty;
//   bool get userHasVirtualCard => hasVirtualCard.value;
//   bool get cardDataIsReady => isCardDataLoaded.value;

//   AppCache() {
//     startAutomaticCleanup();
//   }

//   @override
//   void dispose() {
//     automaticCleanupTimer?.cancel();
//     sessionStateStream.close();
//     super.dispose();
//   }

//   // 🚀 PRODUCTION: Core cache methods with error handling
//   void set(String key, dynamic value, {Duration? ttl}) {
//     try {
//       removeOldItemsIfNeeded();

//       dataStorage[key] = CacheEntry(
//         value: value,
//         timestamp: DateTime.now(),
//         ttl: ttl ?? shortTermCache,
//       );

//       notifyListeners();
//     } catch (e) {
//       debugPrint('Cache set error: $e');
//     }
//   }

//   T? get<T>(String key) {
//     try {
//       final cachedItem = dataStorage[key];
//       if (cachedItem == null) return null;

//       if (cachedItem.hasExpired) {
//         dataStorage.remove(key);
//         return null;
//       }

//       // Update access time for LRU
//       cachedItem.lastAccessedTime = DateTime.now();
//       return cachedItem.value as T?;
//     } catch (e) {
//       debugPrint('Cache get error: $e');
//       return null;
//     }
//   }

//   void remove(String key) {
//     dataStorage.remove(key);
//     notifyListeners();
//   }

//   void clear() {
//     dataStorage.clear();
//     notifyListeners();
//   }

//   // 🚀 PRODUCTION: Memory management
//   void removeOldItemsIfNeeded() {
//     if (dataStorage.length >= maximumCacheSize) {
//       // Remove oldest accessed entries
//       final sortedEntries = dataStorage.entries.toList()
//         ..sort((a, b) =>
//             a.value.lastAccessedTime.compareTo(b.value.lastAccessedTime));

//       // Remove 20% of cache
//       final itemsToRemove = (maximumCacheSize * 0.2).round();
//       for (int i = 0; i < itemsToRemove && i < sortedEntries.length; i++) {
//         dataStorage.remove(sortedEntries[i].key);
//       }

//       debugPrint('🧹 Evicted $itemsToRemove cache entries');
//     }
//   }

//   void startAutomaticCleanup() {
//     automaticCleanupTimer = Timer.periodic(const Duration(minutes: 5), (_) {
//       removeExpiredItems();
//     });
//   }

//   void removeExpiredItems() {
//     final expiredKeys = dataStorage.entries
//         .where((entry) => entry.value.hasExpired)
//         .map((entry) => entry.key)
//         .toList();

//     for (final key in expiredKeys) {
//       dataStorage.remove(key);
//     }

//     if (expiredKeys.isNotEmpty) {
//       debugPrint('🧹 Auto-cleaned ${expiredKeys.length} expired entries');
//     }
//   }

//   // 🚀 PRODUCTION: Crypto cache methods
//   void saveCryptoData(String key, dynamic value) {
//     set(key, value, ttl: shortTermCache);
//   }

//   T? getCryptoData<T>(String key) {
//     return get<T>(key);
//   }

//   // 🚀 PRODUCTION: Transaction cache with defensive copying
//   void saveTransactionHistory(List<Map<String, dynamic>> transactions) {
//     if (transactions.isEmpty) return;

//     final transactionCopy =
//         transactions.map((tx) => Map<String, dynamic>.from(tx)).toList();
//     set('transaction_history', transactionCopy, ttl: mediumTermCache);
//     debugPrint("💾 Cached ${transactions.length} transactions");
//   }

//   List<Map<String, dynamic>>? getStoredTransactionHistory() {
//     final cachedTransactions =
//         get<List<Map<String, dynamic>>>('transaction_history');
//     if (cachedTransactions != null) {
//       debugPrint(
//           "⚡ Using cached transactions: ${cachedTransactions.length} items");
//       // Return defensive copy
//       return cachedTransactions
//           .map((tx) => Map<String, dynamic>.from(tx))
//           .toList();
//     }
//     return null;
//   }

//   // 🚀 PRODUCTION: Card transaction cache
//   void saveCardTransactions(List<Map<String, dynamic>> transactions) {
//     if (transactions.isEmpty) return;

//     final transactionCopy =
//         transactions.map((tx) => Map<String, dynamic>.from(tx)).toList();
//     set('card_transactions', transactionCopy, ttl: const Duration(minutes: 5));
//     debugPrint("💾 Cached ${transactions.length} card transactions");
//   }

//   List<Map<String, dynamic>>? getStoredCardTransactions() {
//     final cachedCardTransactions =
//         get<List<Map<String, dynamic>>>('card_transactions');
//     if (cachedCardTransactions != null) {
//       debugPrint(
//           "⚡ Using cached card transactions: ${cachedCardTransactions.length} items");
//       return cachedCardTransactions
//           .map((tx) => Map<String, dynamic>.from(tx))
//           .toList();
//     }
//     return null;
//   }

//   // 🚀 PRODUCTION: Bills cache methods
//   void saveAirtimeProviders(List<BillService> providers) {
//     if (providers.isEmpty) return;

//     set('airtime_providers', List<BillService>.from(providers),
//         ttl: longTermCache);
//     debugPrint("💾 Cached ${providers.length} airtime providers");
//   }

//   List<BillService>? getStoredAirtimeProviders() {
//     final cachedProviders = get<List<BillService>>('airtime_providers');
//     if (cachedProviders != null) {
//       debugPrint(
//           "⚡ Using cached airtime providers: ${cachedProviders.length} items");
//     }
//     return cachedProviders;
//   }

//   void saveCableProviders(List<BillService> providers) {
//     if (providers.isEmpty) return;

//     set('cable_providers', List<BillService>.from(providers),
//         ttl: longTermCache);
//     debugPrint("💾 Cached ${providers.length} cable providers");
//   }

//   List<BillService>? getStoredCableProviders() {
//     final cachedCableProviders = get<List<BillService>>('cable_providers');
//     if (cachedCableProviders != null) {
//       debugPrint(
//           "⚡ Using cached cable providers: ${cachedCableProviders.length} items");
//     }
//     return cachedCableProviders;
//   }

//   // 🚀 PRODUCTION: Cache validation
//   bool isCacheDataValid(String key) {
//     final cachedItem = dataStorage[key];
//     return cachedItem != null && !cachedItem.hasExpired;
//   }

//   bool get transactionHistoryIsStillFresh =>
//       isCacheDataValid('transaction_history');
//   bool get cardTransactionsAreStillFresh =>
//       isCacheDataValid('card_transactions');
//   bool get airtimeProvidersAreStillFresh =>
//       isCacheDataValid('airtime_providers');
//   bool get cableProvidersAreStillFresh => isCacheDataValid('cable_providers');

//   // 🚀 PRODUCTION: Clear methods
//   void clearStoredTransactionHistory() {
//     remove('transaction_history');
//     debugPrint("🗑️ Transaction history cache cleared");
//   }

//   void clearStoredCardData() {
//     remove('card_transactions');
//     cachedCardId = null;
//     hasVirtualCard.value = false;
//     isCardDataLoaded.value = false;
//     cardModel = ValueNotifier(CardModel());
//     debugPrint("🗑️ Card cache cleared");
//   }

//   void clearStoredAirtimeProviders() {
//     remove('airtime_providers');
//     debugPrint("🗑️ Airtime providers cache cleared");
//   }

//   void clearStoredCableProviders() {
//     remove('cable_providers');
//     debugPrint("🗑️ Cable providers cache cleared");
//   }

//   void clearAllCryptoData() {
//     final cryptoDataKeys = dataStorage.keys
//         .where((key) =>
//             key.startsWith('market_') ||
//             key.startsWith('chart_') ||
//             key.startsWith('ticker_') ||
//             key.startsWith('stats_'))
//         .toList();

//     for (final key in cryptoDataKeys) {
//       dataStorage.remove(key);
//     }

//     debugPrint("🗑️ Crypto cache cleared (${cryptoDataKeys.length} entries)");
//     notifyListeners();
//   }

//   // 🚀 PRODUCTION: Reset with proper cleanup
//   void resetAllCachedData() {
//     clear();

//     // Reset ValueNotifiers properly
//     inflowAndOutflow.value = null;
//     cardModel?.value = CardModel();
//     hasVirtualCard.value = false;
//     isCardDataLoaded.value = false;
//     cachedCardId = null;

//     debugPrint("🔄 App cache reset completely");
//   }

//   // 🚀 PRODUCTION: Cache metrics for monitoring
//   Map<String, dynamic> getCacheStatusReport() {
//     return {
//       'total_entries': dataStorage.length,
//       'max_size': maximumCacheSize,
//       'memory_usage':
//           '${(dataStorage.length / maximumCacheSize * 100).toStringAsFixed(1)}%',
//       'expired_count': dataStorage.values.where((e) => e.hasExpired).length,
//     };
//   }

//   void printCacheStatusToDebug() {
//     final statusReport = getCacheStatusReport();
//     debugPrint(
//         "📊 Cache: ${statusReport['total_entries']}/${statusReport['max_size']} entries, ${statusReport['memory_usage']} full");
//   }

//   // Helper getters
//   bool get hasInstantTransactionData => transactionHistoryIsStillFresh;
//   bool get hasInstantBillsData => airtimeProvidersAreStillFresh;
//   bool get hasInstantCryptoData => isCacheDataValid('market_prices_100');

//   // 🚀 BACKWARD COMPATIBILITY: Keep old method names for existing code
//   void cacheTransactionHistory(List<Map<String, dynamic>> transactions) =>
//       saveTransactionHistory(transactions);

//   List<Map<String, dynamic>>? getCachedTransactionHistory() =>
//       getStoredTransactionHistory();

//   void cacheCardTransactions(List<Map<String, dynamic>> transactions) =>
//       saveCardTransactions(transactions);

//   List<Map<String, dynamic>>? getFreshTransactions() =>
//       getStoredCardTransactions();

//   void cacheAirtimeProviders(List<BillService> providers) =>
//       saveAirtimeProviders(providers);

//   List<BillService>? getCachedAirtimeProviders() => getStoredAirtimeProviders();

//   void cacheCableProviders(List<BillService> providers) =>
//       saveCableProviders(providers);

//   List<BillService>? getCachedCableProviders() => getStoredCableProviders();

//   void setCryptoData(String key, dynamic value) => saveCryptoData(key, value);

//   bool isCacheValid(String key) => isCacheDataValid(key);

//   bool get isTransactionHistoryCacheFresh => transactionHistoryIsStillFresh;

//   bool get isCardCacheFresh => cardTransactionsAreStillFresh;

//   bool get isAirtimeProvidersCacheFresh => airtimeProvidersAreStillFresh;

//   bool get isCableProvidersCacheFresh => cableProvidersAreStillFresh;

//   void clearTransactionHistoryCache() => clearStoredTransactionHistory();

//   void clearCardCache() => clearStoredCardData();

//   void clearAirtimeProvidersCache() => clearStoredAirtimeProviders();

//   void clearCableProvidersCache() => clearStoredCableProviders();

//   void clearCryptoCache() => clearAllCryptoData();

//   void resetAppCache() => resetAllCachedData();

//   Map<String, dynamic> getCacheStatus() => getCacheStatusReport();

//   void debugCacheStatus() => printCacheStatusToDebug();
// }

// // 🚀 PRODUCTION: Cache entry with LRU support
// class CacheEntry {
//   final dynamic value;
//   final DateTime timestamp;
//   final Duration ttl;
//   DateTime lastAccessedTime;

//   CacheEntry({
//     required this.value,
//     required this.timestamp,
//     required this.ttl,
//   }) : lastAccessedTime = timestamp;

//   bool get hasExpired => DateTime.now().difference(timestamp) > ttl;
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:local_session_timeout/local_session_timeout.dart';
import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
import 'package:mxe_mobile/core/enum/status-enum.dart';
import 'package:mxe_mobile/core/model/airtime-and-data-beneficiary-response.dart';
import 'package:mxe_mobile/core/model/card-response.dart';
import 'package:mxe_mobile/core/model/inflow-model.dart';
import 'package:mxe_mobile/core/model/insights-model.dart';
import 'package:mxe_mobile/core/model/on-device-auth-info.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';
import 'package:mxe_mobile/locator.dart';
import '../model/withdrawal-beneficiary-response.dart';

final appCache = getIt<AppCache>();

class AppCache extends ChangeNotifier {
  // App State
  int homePageIndex = 0;
  int cryptoHomePageIndex = 0;
  final sessionStateStream = StreamController<SessionState>.broadcast();
  OnDeviceAuthInfo? cachedAuthInfo;

  // Financial Data - Keep your existing structure
  ValueNotifier<InflowAndOutflowModel?> inflowAndOutflow = ValueNotifier(null);
  ValueNotifier<InsightsTimeLineEnum> insightTimeline =
      ValueNotifier(InsightsTimeLineEnum.sevenDays);
  TransferCurrency? insightCurrency;
  ValueNotifier<InsightAndStatsModel> insightModel =
      ValueNotifier(InsightAndStatsModel());
  ValueNotifier<List<WithdrawalBeneficiary>> cacheWithdrawalBeneficiaries =
      ValueNotifier([]);
  ValueNotifier<List<AirtimeDataBeneficiaryResponse>> airtimeDataBeneficiary =
      ValueNotifier([]);
  ValueNotifier<List<BillService>> cachedBillServices = ValueNotifier([]);
  ValueNotifier<String?> currentServiceId = ValueNotifier(null);

  // Card Data
  ValueNotifier<CardModel>? cardModel = ValueNotifier(CardModel());
  ValueNotifier<bool> hasVirtualCard = ValueNotifier(false);
  ValueNotifier<bool> isCardDataLoaded = ValueNotifier(false);
  String? cachedCardId;

  // 🚀 PRODUCTION: Enhanced cache with memory management
  final Map<String, CacheEntry> _dataStorage = {};
  Timer? _automaticCleanupTimer;
  Timer? _memoryMonitorTimer;

  // 🚀 PRODUCTION: Better cache limits and TTL
  static const int _maxCacheSize = 50; // Reduced from 100
  static const int _maxMemoryMB = 10; // Maximum cache memory usage
  static const Duration _shortTermCache = Duration(minutes: 2);
  static const Duration _mediumTermCache = Duration(minutes: 15); // Reduced from 30
  static const Duration _longTermCache = Duration(hours: 2); // Reduced from 6

  // 🚀 PRODUCTION: Cache priorities for intelligent eviction
  static const Map<String, int> _cachePriorities = {
    'transaction_history': 10, // Highest priority
    'wallet_balance': 9,
    'airtime_providers': 8,
    'cable_providers': 8,
    'electricity_providers': 8,
    'card_transactions': 7,
    'market_prices': 6,
    'chart_data': 3, // Lower priority
    'stats_data': 2,
  };

  // Getters
  bool get hasCachedBillServices => cachedBillServices.value.isNotEmpty;
  bool get userHasVirtualCard => hasVirtualCard.value;
  bool get cardDataIsReady => isCardDataLoaded.value;

  AppCache() {
    _startAutomaticCleanup();
    _startMemoryMonitoring();
  }

  @override
  void dispose() {
    _automaticCleanupTimer?.cancel();
    _memoryMonitorTimer?.cancel();
    sessionStateStream.close();
    super.dispose();
  }

  // 🚀 PRODUCTION: Enhanced core cache methods
  void set(String key, dynamic value, {Duration? ttl}) {
    try {
      if (value == null) return; // Don't cache null values
      
      _enforceMemoryLimits();

      _dataStorage[key] = CacheEntry(
        value: value,
        timestamp: DateTime.now(),
        ttl: ttl ?? _shortTermCache,
        priority: _getCachePriority(key),
      );

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Cache set error for key "$key": $e');
    }
  }

  T? get<T>(String key) {
    try {
      final cachedItem = _dataStorage[key];
      if (cachedItem == null) return null;

      if (cachedItem.hasExpired) {
        _dataStorage.remove(key);
        return null;
      }

      // Update access time for LRU
      cachedItem.lastAccessedTime = DateTime.now();
      return cachedItem.value as T?;
    } catch (e) {
      debugPrint('❌ Cache get error for key "$key": $e');
      return null;
    }
  }

  void remove(String key) {
    _dataStorage.remove(key);
    notifyListeners();
  }

  void clear() {
    _dataStorage.clear();
    notifyListeners();
    debugPrint('🗑️ Cache completely cleared');
  }

  // 🚀 PRODUCTION: Intelligent memory management
  void _enforceMemoryLimits() {
    if (_dataStorage.length >= _maxCacheSize) {
      _evictLeastImportantEntries();
    }
  }

  void _evictLeastImportantEntries() {
    // Sort by priority (lower priority first) then by last access time
    final sortedEntries = _dataStorage.entries.toList()
      ..sort((a, b) {
        // First sort by priority
        final priorityComparison = a.value.priority.compareTo(b.value.priority);
        if (priorityComparison != 0) return priorityComparison;
        
        // Then by last access time (oldest first)
        return a.value.lastAccessedTime.compareTo(b.value.lastAccessedTime);
      });

    // Remove 30% of cache, starting with lowest priority
    final itemsToRemove = (_maxCacheSize * 0.3).round();
    for (int i = 0; i < itemsToRemove && i < sortedEntries.length; i++) {
      _dataStorage.remove(sortedEntries[i].key);
    }

    debugPrint('🧹 Evicted $itemsToRemove cache entries (priority-based)');
  }

  int _getCachePriority(String key) {
    for (final entry in _cachePriorities.entries) {
      if (key.contains(entry.key)) {
        return entry.value;
      }
    }
    return 1; // Default low priority
  }

  void _startAutomaticCleanup() {
    _automaticCleanupTimer = Timer.periodic(const Duration(minutes: 3), (_) {
      _removeExpiredItems();
    });
  }

  void _startMemoryMonitoring() {
    _memoryMonitorTimer = Timer.periodic(const Duration(minutes: 10), (_) {
      _checkMemoryUsage();
    });
  }

  void _removeExpiredItems() {
    final expiredKeys = _dataStorage.entries
        .where((entry) => entry.value.hasExpired)
        .map((entry) => entry.key)
        .toList();

    for (final key in expiredKeys) {
      _dataStorage.remove(key);
    }

    if (expiredKeys.isNotEmpty) {
      debugPrint('🧹 Auto-cleaned ${expiredKeys.length} expired entries');
    }
  }

  void _checkMemoryUsage() {
    final currentSize = _dataStorage.length;
    final usagePercent = (currentSize / _maxCacheSize * 100).round();
    
    if (usagePercent > 80) {
      debugPrint('⚠️ Cache usage high: $usagePercent% - triggering cleanup');
      _evictLeastImportantEntries();
    }
  }

  // 🚀 PRODUCTION: Transaction cache with better validation
  void cacheTransactionHistory(List<Map<String, dynamic>> transactions) {
    if (transactions.isEmpty) return;

    try {
      final validTransactions = transactions
          .where((tx) => tx['id'] != null || tx['_id'] != null)
          .map((tx) => Map<String, dynamic>.from(tx))
          .toList();

      if (validTransactions.isNotEmpty) {
        set('transaction_history', validTransactions, ttl: _mediumTermCache);
        debugPrint("💾 Cached ${validTransactions.length} valid transactions");
      }
    } catch (e) {
      debugPrint('❌ Error caching transactions: $e');
    }
  }

  List<Map<String, dynamic>>? getCachedTransactionHistory() {
    try {
      final cached = get<List<Map<String, dynamic>>>('transaction_history');
      if (cached != null) {
        debugPrint("⚡ Retrieved ${cached.length} cached transactions");
        return cached.map((tx) => Map<String, dynamic>.from(tx)).toList();
      }
    } catch (e) {
      debugPrint('❌ Error retrieving cached transactions: $e');
    }
    return null;
  }

  // 🚀 PRODUCTION: Enhanced Bills provider cache methods
  void cacheAirtimeProviders(List<BillService> providers) {
    if (providers.isEmpty) return;

    try {
      final validProviders = providers
          .where((p) => p.name.isNotEmpty && p.code.isNotEmpty)
          .toList();

      if (validProviders.isNotEmpty) {
        set('airtime_providers', List<BillService>.from(validProviders), 
            ttl: _longTermCache);
        debugPrint("💾 Cached ${validProviders.length} airtime providers");
      }
    } catch (e) {
      debugPrint('❌ Error caching airtime providers: $e');
    }
  }

  List<BillService>? getCachedAirtimeProviders() {
    try {
      final cached = get<List<BillService>>('airtime_providers');
      if (cached != null) {
        debugPrint("⚡ Retrieved ${cached.length} cached airtime providers");
      }
      return cached;
    } catch (e) {
      debugPrint('❌ Error retrieving airtime providers: $e');
      return null;
    }
  }

  void cacheCableProviders(List<BillService> providers) {
    if (providers.isEmpty) return;

    try {
      final validProviders = providers
          .where((p) => p.name.isNotEmpty && p.code.isNotEmpty)
          .toList();

      if (validProviders.isNotEmpty) {
        set('cable_providers', List<BillService>.from(validProviders), 
            ttl: _longTermCache);
        debugPrint("💾 Cached ${validProviders.length} cable providers");
      }
    } catch (e) {
      debugPrint('❌ Error caching cable providers: $e');
    }
  }

  List<BillService>? getCachedCableProviders() {
    try {
      final cached = get<List<BillService>>('cable_providers');
      if (cached != null) {
        debugPrint("⚡ Retrieved ${cached.length} cached cable providers");
      }
      return cached;
    } catch (e) {
      debugPrint('❌ Error retrieving cable providers: $e');
      return null;
    }
  }

  // 🚀 NEW: Electricity provider cache methods
  void cacheElectricityProviders(List<BillService> providers) {
    if (providers.isEmpty) return;

    try {
      final validProviders = providers
          .where((p) => p.name.isNotEmpty && p.code.isNotEmpty)
          .toList();

      if (validProviders.isNotEmpty) {
        set('electricity_providers', List<BillService>.from(validProviders), 
            ttl: _longTermCache);
        debugPrint("💾 Cached ${validProviders.length} electricity providers");
      }
    } catch (e) {
      debugPrint('❌ Error caching electricity providers: $e');
    }
  }

  List<BillService>? getCachedElectricityProviders() {
    try {
      final cached = get<List<BillService>>('electricity_providers');
      if (cached != null) {
        debugPrint("⚡ Retrieved ${cached.length} cached electricity providers");
      }
      return cached;
    } catch (e) {
      debugPrint('❌ Error retrieving electricity providers: $e');
      return null;
    }
  }

  // 🚀 PRODUCTION: Card transaction cache with better error handling
  void cacheCardTransactions(List<Map<String, dynamic>> transactions) {
    if (transactions.isEmpty) return;

    try {
      final validTransactions = transactions
          .where((tx) => tx['amount'] != null)
          .map((tx) => Map<String, dynamic>.from(tx))
          .toList();

      if (validTransactions.isNotEmpty) {
        set('card_transactions', validTransactions, ttl: Duration(minutes: 5));
        debugPrint("💾 Cached ${validTransactions.length} card transactions");
      }
    } catch (e) {
      debugPrint('❌ Error caching card transactions: $e');
    }
  }

  List<Map<String, dynamic>>? getCachedCardTransactions() {
    try {
      final cached = get<List<Map<String, dynamic>>>('card_transactions');
      if (cached != null) {
        debugPrint("⚡ Retrieved ${cached.length} cached card transactions");
        return cached.map((tx) => Map<String, dynamic>.from(tx)).toList();
      }
    } catch (e) {
      debugPrint('❌ Error retrieving card transactions: $e');
    }
    return null;
  }

  // 🚀 PRODUCTION: Cache validation methods
  bool isCacheDataValid(String key) {
    try {
      final cachedItem = _dataStorage[key];
      return cachedItem != null && !cachedItem.hasExpired;
    } catch (e) {
      return false;
    }
  }

  // Add to AppCache class:

void cacheFavoriteSymbols(Set<String> favorites) {
  set('favoriteSymbols', favorites.toList(), ttl: _longTermCache);
  debugPrint("💾 Cached ${favorites.length} favorite symbols");
}

Set<String>? getCachedFavoriteSymbols() {
  final cached = get<List<dynamic>>('favoriteSymbols');
  if (cached != null) {
    debugPrint("⚡ Retrieved ${cached.length} cached favorites");
    return Set<String>.from(cached);
  }
  return null;
}

void cacheUserWatchlist(List<Map<String, dynamic>> watchlist) {
  if (watchlist.isEmpty) return;
  set('userWatchlist', watchlist, ttl: _mediumTermCache);
  debugPrint("💾 Cached ${watchlist.length} watchlist items");
}

List<Map<String, dynamic>>? getCachedUserWatchlist() {
  final cached = get<List<Map<String, dynamic>>>('userWatchlist');
  if (cached != null) {
    debugPrint("⚡ Retrieved ${cached.length} cached watchlist items");
  }
  return cached;
}

  // Cache freshness getters
  bool get isTransactionHistoryCacheFresh => isCacheDataValid('transaction_history');
  bool get isCardTransactionsCacheFresh => isCacheDataValid('card_transactions');
  bool get isAirtimeProvidersCacheFresh => isCacheDataValid('airtime_providers');
  bool get isCableProvidersCacheFresh => isCacheDataValid('cable_providers');
  bool get isElectricityProvidersCacheFresh => isCacheDataValid('electricity_providers');

  // Clear methods
  void clearTransactionHistoryCache() {
    remove('transaction_history');
    debugPrint("🗑️ Transaction history cache cleared");
  }

  void clearCardCache() {
    remove('card_transactions');
    cachedCardId = null;
    hasVirtualCard.value = false;
    isCardDataLoaded.value = false;
    cardModel = ValueNotifier(CardModel());
    debugPrint("🗑️ Card cache cleared");
  }

  void clearAirtimeProvidersCache() {
    remove('airtime_providers');
    debugPrint("🗑️ Airtime providers cache cleared");
  }

  void clearCableProvidersCache() {
    remove('cable_providers');
    debugPrint("🗑️ Cable providers cache cleared");
  }

  void clearElectricityProvidersCache() {
    remove('electricity_providers');
    debugPrint("🗑️ Electricity providers cache cleared");
  }

  void clearCryptoCache() {
    final cryptoKeys = _dataStorage.keys
        .where((key) => key.startsWith('market_') || 
                       key.startsWith('chart_') || 
                       key.startsWith('ticker_'))
        .toList();

    for (final key in cryptoKeys) {
      _dataStorage.remove(key);
    }

    debugPrint("🗑️ Crypto cache cleared (${cryptoKeys.length} entries)");
  }

  // 🚀 PRODUCTION: Enhanced metrics and monitoring
  Map<String, dynamic> getCacheStatus() {
    final totalEntries = _dataStorage.length;
    final expiredCount = _dataStorage.values.where((e) => e.hasExpired).length;
    final validEntries = totalEntries - expiredCount;

    return {
      'total_entries': totalEntries,
      'valid_entries': validEntries,
      'expired_entries': expiredCount,
      'max_size': _maxCacheSize,
      'usage_percent': (totalEntries / _maxCacheSize * 100).round(),
      'health_score': _calculateHealthScore(),
      'top_keys': _getTopKeys(),
    };
  }

  int _calculateHealthScore() {
    if (_dataStorage.isEmpty) return 100;
    
    final expiredRatio = _dataStorage.values.where((e) => e.hasExpired).length / _dataStorage.length;
    final usageRatio = _dataStorage.length / _maxCacheSize;
    
    return ((1 - expiredRatio) * (1 - usageRatio) * 100).round().clamp(0, 100);
  }

  List<String> _getTopKeys() {
    return _dataStorage.entries
        .map((e) => e.key)
        .take(5)
        .toList();
  }

  void debugCacheStatus() {
    final status = getCacheStatus();
    debugPrint("📊 Cache Status: ${status['valid_entries']}/${status['max_size']} entries, "
               "${status['usage_percent']}% full, health: ${status['health_score']}%");
  }

  // Helper getters for quick access
  bool get hasInstantTransactionData => isTransactionHistoryCacheFresh;
  bool get hasInstantBillsData => isAirtimeProvidersCacheFresh;
  bool get hasInstantCardData => isCardTransactionsCacheFresh;

  // 🚀 PRODUCTION: Safe reset with proper cleanup
  void resetAllCachedData() {
    try {
      clear();
      
      // Reset ValueNotifiers safely
      inflowAndOutflow.value = null;
      cardModel?.value = CardModel();
      hasVirtualCard.value = false;
      isCardDataLoaded.value = false;
      cachedCardId = null;
      
      debugPrint("🔄 App cache reset successfully");
    } catch (e) {
      debugPrint("❌ Error resetting cache: $e");
    }
  }
}

// 🚀 PRODUCTION: Enhanced cache entry with priority support
class CacheEntry {
  final dynamic value;
  final DateTime timestamp;
  final Duration ttl;
  final int priority;
  DateTime lastAccessedTime;

  CacheEntry({
    required this.value,
    required this.timestamp,
    required this.ttl,
    this.priority = 1,
  }) : lastAccessedTime = timestamp;

  bool get hasExpired => DateTime.now().difference(timestamp) > ttl;
  
  // Calculate entry age in minutes
  double get ageInMinutes => DateTime.now().difference(timestamp).inMinutes.toDouble();
  
  // Calculate priority score (higher is more important to keep)
  double get priorityScore {
    final ageFactor = 1.0 / (1.0 + ageInMinutes / 60.0); // Decreases with age
    return priority * ageFactor;
  }
}