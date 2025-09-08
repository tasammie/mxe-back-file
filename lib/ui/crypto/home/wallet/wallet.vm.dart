import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/services/web-services/crypto-api-file.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/walletModel.dart';
import 'package:mxe_mobile/ui/crypto/trade/currency/chartModel.dart';

class CryptoWalletViewModel extends BaseViewModel {
  final UserApiService _userApi;
  final CryptoMarketApiService _cryptoApi;
  final AppCache _cache;

  CryptoWalletViewModel(this._userApi, this._cryptoApi, this._cache);

  // UI State
  ValueNotifier<bool> show = ValueNotifier(true);

  // Add missing properties that the UI needs
  List<Map<String, dynamic>> marketPrices = [];

  // Exchange Rate - needed for wallet swap functionality
  ValueNotifier<String> selectedCurrency = ValueNotifier('btc');
  ValueNotifier<double> currentExchangeRate = ValueNotifier(0.0);
  ValueNotifier<bool> isLoadingRate = ValueNotifier(false);
  ValueNotifier<String> rateError = ValueNotifier('');

  // Chart data - needed for some wallet views
  List<CandleData> _candlestickData = [];
  List<CandleData> get candleData => _candlestickData;

  // Wallet Data
  List<Wallet> wallets = [];
  List<Map<String, dynamic>> allTransactions = [];
  List<Map<String, dynamic>> pendingTransactions = [];
  List<Map<String, dynamic>> completedTransactions = [];

  // 🚀 FIX: Track initialization state
  bool _isInitialized = false;
  bool _isRefreshing = false;

  // void init() {
  //   show.value =
  //       userService.userCredentials.value.displayWalletBalance ?? false;

  //   // 🚀 FIX: Only load if not already initialized
  //   if (!_isInitialized) {
  //     loadCachedDataFirst(); // Load cached data immediately for fast UI
  //     loadFreshDataInBackground(); // Then load fresh data in background
  //     _isInitialized = true;
  //   } else {
  //     // Just notify listeners if already initialized
  //     notifyListeners();
  //   }
  // }

  // In your CryptoWalletViewModel, replace the init() method with this:

  // void init() {
  //   show.value =
  //       userService.userCredentials.value.displayWalletBalance ?? false;

  //   // Only load if not already initialized
  //   if (!_isInitialized) {
  //     loadCachedDataFirst(); // Load cached data immediately for fast UI

  //     // Use Future.microtask to avoid setState during build
  //     Future.microtask(() async {
  //       await loadFreshDataInBackground(); // Then load fresh data in background
  //       _isInitialized = true;
  //     });
  //   }
  //   // DON'T call notifyListeners() here - it causes setState during build
  // } 

  void init() {
  show.value = userService.userCredentials.value.displayWalletBalance ?? false;

  // Only load if not already initialized
  if (!_isInitialized) {
    loadCachedDataFirst(); // Load cached data immediately for fast UI
    
    // Use Future.microtask to avoid setState during build
    Future.microtask(() async {
      await loadFreshDataInBackground(); // Then load fresh data in background
      _isInitialized = true;
    });
  }
  // DON'T call notifyListeners() here - it causes setState during build
}

  @override
  void dispose() {
    show.dispose();
    selectedCurrency.dispose();
    currentExchangeRate.dispose();
    isLoadingRate.dispose();
    rateError.dispose();
    super.dispose();
  }

  // 🚀 FIX: Load cached data first for instant UI

  void loadCachedDataFirst() {
    try {
      debugPrint("🔍 CACHE: Loading cached data");

      // Load cached market prices
      marketPrices =
          List<Map<String, dynamic>>.from(_cache.get('marketPrices') ?? []);
      debugPrint("🔍 CACHE: Loaded ${marketPrices.length} market prices");

      // Load cached wallet data if available
      final cachedWallets = _cache.get('user_wallets');
      if (cachedWallets != null) {
        debugPrint("🔍 CACHE: Found cached wallets: $cachedWallets");
        _processWalletData(cachedWallets as List<dynamic>);
      } else {
        debugPrint("🔍 CACHE: No cached wallets found");
      }

      // Load cached transactions if available
      final cachedTransactions = _cache.getCachedTransactionHistory();
      if (cachedTransactions != null) {
        debugPrint(
            "🔍 CACHE: Found ${cachedTransactions.length} cached transactions");
        _processTransactions(cachedTransactions);
      } else {
        debugPrint("🔍 CACHE: No cached transactions found");
      }

      debugPrint("⚡ Loaded cached wallet data instantly");
      notifyListeners();
    } catch (e) {
      debugPrint("⚠️ Cache loading error: $e");
    }
  }

  Future<void> loadFreshDataInBackground() async {
    if (_isRefreshing) return;
    _isRefreshing = true;

    try {
      final futures = <Future>[];

      if (!_cache.isCacheDataValid('marketPrices')) {
        futures.add(_refreshMarketPrices());
      }

      // 🚨 FIX: Always fetch wallets if we don't have them
      if (!_cache.isCacheDataValid('user_wallets') || wallets.isEmpty) {
        futures.add(_refreshWalletData());
      }

      if (!_cache.isTransactionHistoryCacheFresh) {
        futures.add(_refreshTransactions());
      }

      if (futures.isNotEmpty) {
        await Future.wait(futures, eagerError: false);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("⚠️ Background refresh error: $e");
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> _refreshMarketPrices() async {
    try {
      marketPrices = await _cryptoApi.fetchMarketPricesAndCoin(limit: 50);
      _cache.set('marketPrices', marketPrices, ttl: Duration(minutes: 2));
      debugPrint("🔄 Refreshed market prices");
    } catch (e) {
      debugPrint("⚠️ Market prices refresh failed: $e");
    }
  }

  Future<void> _refreshWalletData() async {
    try {
      final walletData = await _fetchWalletData();
      if (walletData != null) {
        _cache.set('user_wallets', walletData, ttl: Duration(minutes: 5));
        _processWalletData(walletData);
        debugPrint("🔄 Refreshed wallet data");
      }
    } catch (e) {
      debugPrint("⚠️ Wallet refresh failed: $e");
    }
  }

  Future<void> _refreshTransactions() async {
    try {
      String? userId = userService.userCredentials.value.id;
      if (userId == null) return;

      final transactions = await _cryptoApi.fetchUserTransactions(userId);
      _cache.cacheTransactionHistory(transactions);
      _processTransactions(transactions);
      debugPrint("🔄 Refreshed transactions");
    } catch (e) {
      debugPrint("⚠️ Transactions refresh failed: $e");
      // Don't fail completely if transactions fail
      allTransactions = [];
      pendingTransactions = [];
      completedTransactions = [];
    }
  }

  void _processWalletData(List<dynamic> walletData) {
    try {
      // Get currency images from market prices
      final currencyImageMap = <String, String>{};
      for (var coin in marketPrices) {
        final symbol = coin['symbol']?.toString().toLowerCase();
        if (symbol != null && coin['image'] != null) {
          currencyImageMap[symbol] = coin['image'].toString();
        }
      }

      wallets = walletData
          .map((wallet) => Wallet(
                name: wallet['name'] ?? 'Unnamed Wallet',
                currency: wallet['currency']?.toLowerCase() ?? 'unknown',
                isCrypto: wallet['is_crypto'] ?? true,
                imageUrl:
                    currencyImageMap[wallet['currency']?.toLowerCase()] ?? '',
                balance:
                    double.tryParse(wallet['balance']?.toString() ?? '0') ??
                        0.0,
                id: wallet['id']?.toString() ?? '',
                image: null,
              ))
          .toList();
    } catch (e) {
      debugPrint("⚠️ Wallet processing error: $e");
    }
  }

  void _processTransactions(List<Map<String, dynamic>> transactions) {
    allTransactions = transactions;
    pendingTransactions = transactions
        .where((t) => t['status']?.toString().toLowerCase() == 'processing')
        .toList();
    completedTransactions = transactions
        .where((t) => t['status']?.toString().toLowerCase() == 'done')
        .toList();
  }

  // Currency rate methods (needed for wallet swap)
  Future<void> setSelectedCurrency(String currencySymbol) async {
    if (selectedCurrency.value == currencySymbol.toLowerCase()) return;

    selectedCurrency.value = currencySymbol.toLowerCase();
    rateError.value = '';

    await fetchCurrentCurrencyRate();
    notifyListeners();
  }

  Future<void> fetchCurrentCurrencyRate() async {
    final currency = selectedCurrency.value;
    if (currency.isEmpty) return;

    isLoadingRate.value = true;
    rateError.value = '';
    notifyListeners();

    try {
      final currencyPair = "${currency}ngn";
      final rateData = await _cryptoApi.getTicker(currencyPair);

      if (rateData.isNotEmpty) {
        final rate = _extractRateFromResponse(rateData);
        currentExchangeRate.value = rate;

        if (rate <= 0) {
          rateError.value = "Rate not available";
        }
      } else {
        rateError.value = "Rate not available";
      }
    } catch (e) {
      rateError.value = "Failed to load rate";
      debugPrint("❌ Rate fetch error: $e");
    } finally {
      isLoadingRate.value = false;
      notifyListeners();
    }
  }

  double _extractRateFromResponse(Map<String, dynamic> data) {
    if (data.containsKey('ticker') && data['ticker'] is Map<String, dynamic>) {
      final ticker = data['ticker'] as Map<String, dynamic>;
      for (String field in ['last', 'sell', 'buy']) {
        final value = ticker[field];
        if (value is num && value > 0) return value.toDouble();
        if (value is String && value.isNotEmpty) {
          final parsed = double.tryParse(value) ?? 0.0;
          if (parsed > 0) return parsed;
        }
      }
    }

    for (String field in ['price', 'rate', 'last']) {
      final value = data[field];
      if (value is num && value > 0) return value.toDouble();
      if (value is String && value.isNotEmpty) {
        final parsed = double.tryParse(value) ?? 0.0;
        if (parsed > 0) return parsed;
      }
    }

    return 0.0;
  }

  // Chart data method (needed if wallet has chart views)
  Future<void> getMarketChartData({
    required String marketSymbol,
    required String period,
    int limit = 30,
    String interval = "1d",
  }) async {
    try {
      String market = marketSymbol.toLowerCase().contains('usdt')
          ? marketSymbol.toLowerCase()
          : "${marketSymbol.toLowerCase()}usdt";

      final data = await _cryptoApi.fetchHistoricalData(
        market: market,
        period: period,
        limit: limit,
        interval: interval,
      );

      if (data.isNotEmpty) {
        _processChartData(data);
      }
    } catch (e) {
      debugPrint("⚠️ Chart data error: $e");
    }
  }

  void _processChartData(List<Map<String, dynamic>> data) {
    _candlestickData.clear();

    for (var dataPoint in data) {
      try {
        _candlestickData.add(CandleData(
          date: DateTime.parse(dataPoint["date"].toString()),
          open: (dataPoint["open"] as num).toDouble(),
          high: (dataPoint["high"] as num).toDouble(),
          low: (dataPoint["low"] as num).toDouble(),
          close: (dataPoint["close"] as num).toDouble(),
          volume: (dataPoint["volume"] as num?)?.toDouble() ?? 0,
          marketCap: (dataPoint["marketCap"] as num?)?.toDouble() ?? 0,
        ));
      } catch (e) {
        debugPrint("⚠️ Chart data point error: $e");
      }
    }
    notifyListeners();
  }

  Future<Map<String, dynamic>> getMarketStats(String market) async {
    try {
      return await _cryptoApi.fetchMarketStats(market);
    } catch (e) {
      debugPrint("⚠️ Market stats error: $e");
      return {};
    }
  }

  Future<List<dynamic>?> _fetchWalletData() async {
    try {
      final userResponse = await _userApi.getUserDetails();
      if (!userResponse.isSuccess) return null;

      final quidaxUserId = userResponse.data?['quidax_user_id'];
      if (quidaxUserId == null) return null;

      final walletResponse = await _cryptoApi.fetchUserWallets(quidaxUserId);
      if (!walletResponse.isSuccess) return null;

      return walletResponse.data as List<dynamic>;
    } catch (e) {
      debugPrint("⚠️ Wallet API error: $e");
      return null;
    }
  }

  // Getters
  bool get hasUserData => wallets.isNotEmpty;
  bool get hasValidRate => currentExchangeRate.value > 0;
  String get formattedExchangeRate {
    if (hasValidRate) {
      return "1 ${selectedCurrency.value.toUpperCase()} = ₦${currentExchangeRate.value.toStringAsFixed(2)}";
    }
    return "Rate not available";
  }
}
