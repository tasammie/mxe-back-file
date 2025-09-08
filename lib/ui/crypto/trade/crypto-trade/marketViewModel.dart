import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/services/crypto-repo.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class CryptoMarketViewModel extends BaseViewModel {
  final CryptoDataService _dataService;
  final AppCache _cache;

  CryptoMarketViewModel(this._dataService, this._cache);

  // Market Data
  List<Map<String, dynamic>> marketPrices = [];
  List<Map<String, dynamic>> allCurrencies = [];
  List<Map<String, dynamic>> watchlistCurrencies = [];
  List<Map<String, dynamic>> topMoversCurrencies = [];

  // Exchange Rate
  ValueNotifier<String> selectedCurrency = ValueNotifier('btc');
  ValueNotifier<double> currentExchangeRate = ValueNotifier(0.0);
  ValueNotifier<bool> isLoadingRate = ValueNotifier(false);
  ValueNotifier<String> rateError = ValueNotifier('');

  // FIXED: Simpler state tracking
  bool _hasFetchedOnce = false;
  bool isInWatchlist(String symbol) => favoriteSymbols.contains(symbol);

  // Getters
  bool get hasValidRate => currentExchangeRate.value > 0;
  Set<String> favoriteSymbols = {};
  String get formattedExchangeRate {
    if (hasValidRate) {
      return "1 ${selectedCurrency.value.toUpperCase()} = ₦${currentExchangeRate.value.toStringAsFixed(2)}";
    }
    return "Rate not available";
  }

  void init() {
    debugPrint("🚀 CryptoMarketViewModel init() called");
    loadCachedDataSync();
    loadUserWatchlist();
    if (!_hasFetchedOnce) {
      fetchDataInBackground();
      _hasFetchedOnce = true;
    }
  }

  @override
  void dispose() {
    selectedCurrency.dispose();
    currentExchangeRate.dispose();
    isLoadingRate.dispose();
    rateError.dispose();
    super.dispose();
  }

  // In CryptoMarketViewModel, add this method
  void refreshWatchlistIfNeeded() {
    if (favoriteSymbols.isEmpty) {
      debugPrint("🔄 Favorites empty, reloading watchlist...");
      loadUserWatchlist();
    }
  }

  // FIXED: Sync cache loading (instant)
  void loadCachedDataSync() {
    try {
      final cachedMarket = _cache.get('marketPrices');
      final cachedAll = _cache.get('allCurrencies');
      final cachedWatch = _cache.get('watchlistCurrencies');
      final cachedTop = _cache.get('topMoversCurrencies');
      final cachedFavorites = _cache.get('favoriteSymbols');
      final cachedWatchlist = _cache.get('userWatchlistData');

      if (cachedMarket != null) {
        marketPrices = List<Map<String, dynamic>>.from(cachedMarket);
        allCurrencies =
            List<Map<String, dynamic>>.from(cachedAll ?? cachedMarket);
        watchlistCurrencies =
            List<Map<String, dynamic>>.from(cachedWatch ?? []);
        topMoversCurrencies = List<Map<String, dynamic>>.from(cachedTop ?? []);

        // If no specific cached data, create from market data
        if (watchlistCurrencies.isEmpty && allCurrencies.isNotEmpty) {
          watchlistCurrencies = allCurrencies.take(3).toList();
        }
        if (topMoversCurrencies.isEmpty && allCurrencies.isNotEmpty) {
          topMoversCurrencies = calculateTopMovers().take(10).toList();
        }

        if (cachedFavorites != null) {
          favoriteSymbols = Set<String>.from(cachedFavorites);
        }

        if (cachedWatchlist != null) {
          watchlistCurrencies =
              List<Map<String, dynamic>>.from(cachedWatchlist);
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("Cache load error: $e");
    }
  }

  // FIXED: Background fetch (no UI blocking)
  void fetchDataInBackground() {
    _dataService.getMarketPrices().then((prices) {
      marketPrices = prices;
      allCurrencies = prices;

      if (prices.isNotEmpty) {
        watchlistCurrencies = prices.take(3).toList();
        topMoversCurrencies = calculateTopMovers().take(10).toList();

        // Cache everything
        _cache.set('marketPrices', prices);
        _cache.set('allCurrencies', prices);
        _cache.set('watchlistCurrencies', watchlistCurrencies);
        _cache.set('topMoversCurrencies', topMoversCurrencies);

        notifyListeners();
      }
    }).catchError((e) {
      debugPrint("Background fetch error: $e");
    });
  }

  // FIXED: Fast top movers calculation
  List<Map<String, dynamic>> calculateTopMovers() {
    if (allCurrencies.isEmpty) return [];

    try {
      return allCurrencies.where((crypto) {
        final percentage = crypto['percentageChange24h'] ??
            crypto['price_change_percentage_24h'] ??
            crypto['percent_change_24h'] ??
            0;
        return percentage != 0;
      }).toList()
        ..sort((a, b) {
          final aChange = _getPercentageChange(a).abs();
          final bChange = _getPercentageChange(b).abs();
          return bChange.compareTo(aChange);
        });
    } catch (e) {
      return allCurrencies.take(10).toList();
    }
  }

  double _getPercentageChange(Map<String, dynamic> crypto) {
    final percentage = crypto['percentageChange24h'] ??
        crypto['price_change_percentage_24h'] ??
        crypto['percent_change_24h'] ??
        0;
    return (percentage is num) ? percentage.toDouble() : 0.0;
  }

  // FIXED: Instant tab switches
  Future<void> fetchAllCurrencies() async {
    // Already have data, just notify
    notifyListeners();
  }

  Future<void> fetchWatchlistCurrencies() async {
    try {
      // ✅ Get fresh watchlist data from API instead of filtering cached data
      watchlistCurrencies = await _dataService.getUserWatchlist();
      debugPrint(
          "🔄 Updated watchlist currencies: ${watchlistCurrencies.length} items");
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Error fetching watchlist currencies: $e");
      // ✅ Fallback to filtering if API fails
      watchlistCurrencies = allCurrencies
          .where((crypto) => favoriteSymbols.contains(crypto['id']))
          .toList();
      notifyListeners();
    }
  }

  Future<void> fetchTopMoversCurrencies() async {
    notifyListeners();
  }

  Future<void> setSelectedCurrency(String currencySymbol) async {
    if (selectedCurrency.value == currencySymbol.toLowerCase()) return;

    selectedCurrency.value = currencySymbol.toLowerCase();
    rateError.value = '';

    await fetchCurrentCurrencyRate();
    notifyListeners();
  }

  Future<void> toggleWatchlist(String id) async {
    final isCurrentlyInWatchlist = favoriteSymbols.contains(id);

    if (isCurrentlyInWatchlist) {
      favoriteSymbols.remove(id);
    } else {
      favoriteSymbols.add(id);
    }
    notifyListeners();

    try {
      //  Make API call in background
      if (isCurrentlyInWatchlist) {
        await _dataService.removeFromWatchlist(id);
      } else {
        await _dataService.addToWatchlist(id);
      }

      // Always refresh watchlist tab with fresh data
      await fetchWatchlistCurrencies();
    } catch (e) {
      // REVERT on error
      if (isCurrentlyInWatchlist) {
        favoriteSymbols.add(id);
      } else {
        favoriteSymbols.remove(id);
      }
      notifyListeners();
      debugPrint("Watchlist toggle error: $e");
    }
  }

  Future<void> loadUserWatchlist() async {
    try {
      debugPrint("🔄 Loading user watchlist...");
      final watchlist = await _dataService.getUserWatchlist();
      debugPrint("📋 Raw watchlist from API: $watchlist");
      debugPrint("📋 Watchlist length: ${watchlist.length}");

      favoriteSymbols = watchlist.map((e) => e['id'].toString()).toSet();
      debugPrint("✅ Parsed favorite symbols: $favoriteSymbols");
      _cache.set('favoriteSymbols', favoriteSymbols.toList());
      _cache.set('userWatchlistData', watchlist);

      fetchWatchlistCurrencies();
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Watchlist load error: $e");
    }
  }

  Future<void> fetchCurrentCurrencyRate() async {
    final currency = selectedCurrency.value;
    if (currency.isEmpty) return;

    isLoadingRate.value = true;
    rateError.value = '';
    notifyListeners();

    try {
      final currencyPair = "${currency}ngn";
      final rateData = await _dataService.getTicker(currencyPair);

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
      debugPrint("Rate fetch error: $e");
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

  // Manual refresh (shows loader)
  Future<void> manualRefresh() async {
    startLoader();

    try {
      final prices = await _dataService.getMarketPrices();
      marketPrices = prices;
      allCurrencies = prices;

      if (allCurrencies.isNotEmpty) {
        watchlistCurrencies = allCurrencies.take(3).toList();
        topMoversCurrencies = calculateTopMovers().take(10).toList();

        _cache.set('marketPrices', prices);
        _cache.set('allCurrencies', prices);
        _cache.set('watchlistCurrencies', watchlistCurrencies);
        _cache.set('topMoversCurrencies', topMoversCurrencies);
      }

      showCustomToast("Market data refreshed");
    } catch (e) {
      debugPrint("Manual refresh error: $e");
      showCustomToast("Refresh failed");
    } finally {
      stopLoader();
      notifyListeners();
    }
  }

  Future<void> refreshData() async {
    await manualRefresh();
  }
}
