import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/services/web-services/crypto-api-file.dart';
import 'package:mxe_mobile/locator.dart';

class CryptoDataService {
  final CryptoMarketApiService apiService;
  final AppCache cache;

  // Request deduplication
  final Map<String, Future> ongoingRequests = {};

  CryptoDataService(this.apiService, this.cache);

  Future<T> getDataWithCaching<T>(
      String cacheKey, Future<T> Function() apiCall) async {
    // Check if request is already running
    if (ongoingRequests.containsKey(cacheKey)) {
      return ongoingRequests[cacheKey] as Future<T>;
    }

    // Check cache first
    final cachedData = cache.get(cacheKey);
    if (cachedData != null && isCacheStillFresh(cacheKey)) {
      return cachedData as T;
    }

    // Make API call
    final apiRequest = apiCall();
    ongoingRequests[cacheKey] = apiRequest;

    try {
      final result = await apiRequest;
      // Cache result
      cache.set(cacheKey, result);
      cache.set('${cacheKey}_timestamp', DateTime.now().millisecondsSinceEpoch);
      return result;
    } finally {
      ongoingRequests.remove(cacheKey);
    }
  }

  bool isCacheStillFresh(String cacheKey) {
    final timestamp = cache.get('${cacheKey}_timestamp');
    if (timestamp == null) return false;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateTime.now().difference(cacheTime).inMinutes < 2;
  }

  // Market Data
  Future<List<Map<String, dynamic>>> getMarketPrices({int limit = 100}) async {
    return getDataWithCaching('market_prices_$limit',
        () => apiService.fetchMarketPricesAndCoin(limit: limit));
  }

// Add these methods to your existing CryptoDataService
// DON'T cache watchlist - always fetch fresh
  Future<List<Map<String, dynamic>>> getUserWatchlist() async {
    return apiService.getUserWatchlist(); // Always fresh
  }

  Future<void> addToWatchlist(String id) async {
    return apiService.addToWatchlist(id);
  }

  Future<void> removeFromWatchlist(String id) async {
    return apiService.removeFromWatchlist(id);
  }

  Future<List<Map<String, dynamic>>> getHistoricalData({
    required String market,
    required String period,
    int limit = 30,
    String interval = "1d",
  }) async {
    return getDataWithCaching(
        'chart_${market}_$period',
        () => apiService.fetchHistoricalData(
              market: market,
              period: period,
              limit: limit,
              interval: interval,
            ));
  }

  Future<Map<String, dynamic>> getTicker(String pair) async {
    return getDataWithCaching('ticker_$pair', () => apiService.getTicker(pair));
  }

  Future<Map<String, dynamic>> getMarketStats(String market) async {
    return getDataWithCaching(
        'stats_$market', () => apiService.fetchMarketStats(market));
  }
}
