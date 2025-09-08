import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/services/crypto-repo.dart';
import 'package:mxe_mobile/ui/crypto/trade/currency/chartModel.dart';

class CryptoTradeViewModel extends BaseViewModel {
  final CryptoDataService _dataService;
  
  CryptoTradeViewModel(this._dataService);
  
  // Chart Data
  List<Map<String, dynamic>> marketChartData = [];
  List<CandleData> _candlestickData = [];
  List<String> _dateLabels = [];
  
  // Loading States
  bool isMarketChartDataLoading = false;
  String? marketChartDataError;
  
  // Getters
  List<CandleData> get candleData => _candlestickData;
  List<String> get dateLabels => _dateLabels;
  
  Future<void> getMarketChartData({
    required String marketSymbol,
    required String period,
    int limit = 30,
    String interval = "1d",
  }) async {
    isMarketChartDataLoading = true;
    marketChartDataError = null;
    notifyListeners();
    
    try {
      String market = marketSymbol.toLowerCase().contains('usdt')
          ? marketSymbol.toLowerCase()
          : "${marketSymbol.toLowerCase()}usdt";
      
      final data = await _dataService.getHistoricalData(
        market: market,
        period: period,
        limit: limit,
        interval: interval,
      );
      
      if (data.isNotEmpty) {
        marketChartData = data;
        _processChartData();
      } else {
        marketChartDataError = "No chart data available";
      }
    } catch (e) {
      marketChartDataError = "Chart data unavailable";
      debugPrint("⚠️ Chart data error: $e");
    } finally {
      isMarketChartDataLoading = false;
      notifyListeners();
    }
  }
  
  void _processChartData() {
    _candlestickData.clear();
    _dateLabels.clear();
    
    for (var dataPoint in marketChartData) {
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
        
        _dateLabels.add(DateFormat('HH:mm')
            .format(DateTime.parse(dataPoint["date"].toString())));
      } catch (e) {
        debugPrint("⚠️ Chart data point error: $e");
      }
    }
  }
  
  Future<Map<String, dynamic>> getMarketStats(String market) async {
    try {
      return await _dataService.getMarketStats(market);
    } catch (e) {
      debugPrint("⚠️ Market stats error: $e");
      return {};
    }
  }
}