import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/services/web-services/bills-services.dart';
import 'package:mxe_mobile/locator.dart';

/// Centralized Bills Service - Handles all bills data with smart caching
class BillsService {
  static final BillsService _instance = BillsService._internal();
  factory BillsService() => _instance;
  BillsService._internal();

  final BillsApiService api = getIt<BillsApiService>();
  final AppCache cache = getIt<AppCache>();

  // In-memory cache for session
  List<BillService>? _airtimeProviders;
  List<BillService>? _cableProviders;
  List<BillService>? _electricityProviders;
  final Map<String, List<DataPlan>> _dataPlansCache = {};
  final Map<String, List<CablePlan>> _cablePlansCache = {};

  // Request deduplication
  Future<List<BillService>>? _airtimeRequest;
  Future<List<BillService>>? _cableRequest;
  Future<List<BillService>>? _electricityRequest;
  final Map<String, Future<List<DataPlan>>> _dataPlansRequests = {};
  final Map<String, Future<List<CablePlan>>> _cablePlansRequests = {};

  // Hardcoded fallbacks using your existing enums
  static List<BillService> get _fallbackAirtimeProviders {
    return networkMetas.map((meta) => BillService(
      id: meta.key.toLowerCase(),
      name: meta.key,
      displayName: meta.key,
      code: meta.key.toLowerCase(),
    )).toList();
  }

  static List<BillService> get _fallbackCableProviders {
    return cableMetas.map((meta) => BillService(
      id: meta.key.toLowerCase(),
      name: meta.key,
      displayName: meta.key,
      code: meta.key.toLowerCase(),
    )).toList();
  }

  static List<BillService> get _fallbackElectricityProviders {
    return ElectricityProviderEnum.values.map((provider) => BillService(
      id: provider.name,
      name: provider.title ?? provider.name,
      displayName: provider.title ?? provider.name,
      code: _getElectricityProviderCode(provider),
    )).toList();
  }

  static String _getElectricityProviderCode(ElectricityProviderEnum provider) {
    // Static mappings based on your existing ViewModel
    const providerCodeMap = {
      'Ibadan Electricity (IBEDC)': '79261A7B-25AA-46A1-8415-B77665BEA67D',
      'Eko Electric': '8E7485D9-1A67-4205-A49D-691E5B78C20D',
      'Ikeja Electricity (IKEDC)': '8F195A43-78B2-491B-A498-0AAB1088BC3F',
      'Abuja Electricity (AEDC)': '13B5041B-7143-46B1-9A88-F355AD7EA1EC',
      'Enugu Disco': '37D6A210-60DC-4892-B12E-72226E244ABB',
      'Port Harcourt Electricity (PHED)': 'A5B4DACC-0391-4887-A76E-2B0584A8C985',
      'KEDCO': '51AE44EA-AF4D-401D-ACB5-8CEE818720AA',
    };

    return providerCodeMap[provider.title] ?? 
           provider.title?.replaceAll(' ', '').toUpperCase() ?? 
           provider.name;
  }

  /// Get airtime providers with smart caching and fallbacks
  Future<List<BillService>> getAirtimeProviders() async {
    // Return cached data immediately if available
    if (_airtimeProviders != null) {
      _refreshAirtimeProvidersInBackground(); // Silent refresh
      return _airtimeProviders!;
    }

    // Check persistent cache
    final cachedProviders = cache.getCachedAirtimeProviders();
    if (cachedProviders != null && cachedProviders.isNotEmpty) {
      _airtimeProviders = cachedProviders;
      _refreshAirtimeProvidersInBackground(); // Silent refresh
      return cachedProviders;
    }

    // Deduplicate requests
    if (_airtimeRequest != null) {
      return await _airtimeRequest!;
    }

    // Fetch fresh data with fallback
    _airtimeRequest = _fetchAirtimeProvidersWithFallback();
    final result = await _airtimeRequest!;
    _airtimeRequest = null;
    return result;
  }

  Future<List<BillService>> _fetchAirtimeProvidersWithFallback() async {
    try {
      final response = await api.getAllAirtimeProviders().timeout(
        const Duration(seconds: 10),
      );

      if (response.success == true && response.data != null) {
        final providers = (response.data as List)
            .map((e) => BillService.fromJson(e))
            .where((p) => p.name?.isNotEmpty == true)
            .toList();

        if (providers.isNotEmpty) {
          _airtimeProviders = providers;
          cache.cacheAirtimeProviders(providers);
          return providers;
        }
      }
    } catch (e) {
      debugPrint('Failed to fetch airtime providers: $e');
    }

    // Fallback to hardcoded providers
    debugPrint('Using fallback airtime providers');
    _airtimeProviders = _fallbackAirtimeProviders;
    return _fallbackAirtimeProviders;
  }

  void _refreshAirtimeProvidersInBackground() {
    if (cache.isAirtimeProvidersCacheFresh) return;

    _fetchAirtimeProvidersWithFallback().then((providers) {
      _airtimeProviders = providers;
    }).catchError((e) {
      debugPrint('Background airtime refresh failed: $e');
    });
  }

  /// Get cable providers with smart caching and fallbacks
  Future<List<BillService>> getCableProviders() async {
    // Return cached data immediately if available
    if (_cableProviders != null) {
      _refreshCableProvidersInBackground(); // Silent refresh
      return _cableProviders!;
    }

    // Check persistent cache
    final cachedProviders = cache.getCachedCableProviders();
    if (cachedProviders != null && cachedProviders.isNotEmpty) {
      _cableProviders = cachedProviders;
      _refreshCableProvidersInBackground(); // Silent refresh
      return cachedProviders;
    }

    // Deduplicate requests
    if (_cableRequest != null) {
      return await _cableRequest!;
    }

    // Fetch fresh data with fallback
    _cableRequest = _fetchCableProvidersWithFallback();
    final result = await _cableRequest!;
    _cableRequest = null;
    return result;
  }

  Future<List<BillService>> _fetchCableProvidersWithFallback() async {
    try {
      final response = await api.getAllCableProviders().timeout(
        const Duration(seconds: 10),
      );

      if (response.success == true && response.data != null) {
        final providers = (response.data as List)
            .map((e) => BillService.fromJson(e))
            .where((p) => p.name?.isNotEmpty == true)
            .toList();

        if (providers.isNotEmpty) {
          _cableProviders = providers;
          cache.cacheCableProviders(providers);
          return providers;
        }
      }
    } catch (e) {
      debugPrint('Failed to fetch cable providers: $e');
    }

    // Fallback to hardcoded providers
    debugPrint('Using fallback cable providers');
    _cableProviders = _fallbackCableProviders;
    return _fallbackCableProviders;
  }

  /// Get electricity providers with smart caching and fallbacks
  Future<List<BillService>> getElectricityProviders() async {
    // Return cached data immediately if available
    if (_electricityProviders != null) {
      _refreshElectricityProvidersInBackground(); // Silent refresh
      return _electricityProviders!;
    }

    // Check persistent cache
    final cachedProviders = cache.getCachedElectricityProviders();
    if (cachedProviders != null && cachedProviders.isNotEmpty) {
      _electricityProviders = cachedProviders;
      _refreshElectricityProvidersInBackground(); // Silent refresh
      return cachedProviders;
    }

    // Deduplicate requests
    if (_electricityRequest != null) {
      return await _electricityRequest!;
    }

    // Fetch fresh data with fallback
    _electricityRequest = _fetchElectricityProvidersWithFallback();
    final result = await _electricityRequest!;
    _electricityRequest = null;
    return result;
  }

  Future<List<BillService>> _fetchElectricityProvidersWithFallback() async {
    try {
      final response = await api.getAllElectricityProviders().timeout(
        const Duration(seconds: 10),
      );

      if (response.success == true && response.data != null) {
        final providers = (response.data as List)
            .map((e) => BillService.fromJson(e))
            .where((p) => p.name?.isNotEmpty == true)
            .toList();

        if (providers.isNotEmpty) {
          _electricityProviders = providers;
          cache.cacheElectricityProviders(providers);
          return providers;
        }
      }
    } catch (e) {
      debugPrint('Failed to fetch electricity providers: $e');
    }

    // Fallback to hardcoded providers
    debugPrint('Using fallback electricity providers');
    _electricityProviders = _fallbackElectricityProviders;
    return _fallbackElectricityProviders;
  }

  void _refreshCableProvidersInBackground() {
    if (cache.isCableProvidersCacheFresh) return;

    _fetchCableProvidersWithFallback().then((providers) {
      _cableProviders = providers;
    }).catchError((e) {
      debugPrint('Background cable refresh failed: $e');
    });
  }

  void _refreshElectricityProvidersInBackground() {
    if (cache.isElectricityProvidersCacheFresh) return;

    _fetchElectricityProvidersWithFallback().then((providers) {
      _electricityProviders = providers;
    }).catchError((e) {
      debugPrint('Background electricity refresh failed: $e');
    });
  }

  /// Get data plans with caching and error handling
  Future<List<DataPlan>> getDataPlans(String providerId) async {
    if (providerId.isEmpty) return [];

    // Return cached data immediately if available
    if (_dataPlansCache.containsKey(providerId)) {
      return _dataPlansCache[providerId]!;
    }

    // Deduplicate requests
    if (_dataPlansRequests.containsKey(providerId)) {
      return await _dataPlansRequests[providerId]!;
    }

    // Fetch fresh data
    _dataPlansRequests[providerId] = _fetchDataPlans(providerId);
    final result = await _dataPlansRequests[providerId]!;
    _dataPlansRequests.remove(providerId);
    return result;
  }

  Future<List<DataPlan>> _fetchDataPlans(String providerId) async {
    try {
      final response = await api.getDataPlans(providerId).timeout(
        const Duration(seconds: 15),
      );

      if (response.success == true && response.data != null) {
        final plans = (response.data as List)
            .map((e) => DataPlan.fromJson(e))
            .where((p) => p.serviceName?.isNotEmpty == true)
            .toList();

        _dataPlansCache[providerId] = plans;
        return plans;
      }
    } catch (e) {
      debugPrint('Failed to fetch data plans for $providerId: $e');
    }

    return [];
  }

  /// Get cable plans with caching and error handling
  Future<List<CablePlan>> getCablePlans(String providerId) async {
    if (providerId.isEmpty) return [];

    // Return cached data immediately if available
    if (_cablePlansCache.containsKey(providerId)) {
      return _cablePlansCache[providerId]!;
    }

    // Deduplicate requests
    if (_cablePlansRequests.containsKey(providerId)) {
      return await _cablePlansRequests[providerId]!;
    }

    // Fetch fresh data
    _cablePlansRequests[providerId] = _fetchCablePlans(providerId);
    final result = await _cablePlansRequests[providerId]!;
    _cablePlansRequests.remove(providerId);
    return result;
  }

  Future<List<CablePlan>> _fetchCablePlans(String providerId) async {
    try {
      final response = await api.getCablePlans(providerId).timeout(
        const Duration(seconds: 15),
      );

      if (response.success == true && response.data != null) {
        final plans = (response.data as List)
            .map((e) => CablePlan.fromJson(e))
            .where((p) => p.serviceName?.isNotEmpty == true)
            .toList();

        _cablePlansCache[providerId] = plans;
        return plans;
      }
    } catch (e) {
      debugPrint('Failed to fetch cable plans for $providerId: $e');
    }

    return [];
  }

  /// Purchase airtime
  Future<bool> purchaseAirtime(AirtimeRequest request) async {
    try {
      final response = await api.buyAirtime(request: request);
      return response.success == true;
    } catch (e) {
      debugPrint('Airtime purchase failed: $e');
      return false;
    }
  }

  /// Purchase data
  Future<bool> purchaseData(DataPurchaseRequest request) async {
    try {
      final response = await api.purchaseData(request);
      return response.success == true;
    } catch (e) {
      debugPrint('Data purchase failed: $e');
      return false;
    }
  }

  /// Purchase cable subscription
Future<bool> purchaseCable(CablePurchaseRequest request) async {
  try {
    final response = await api.purchaseCable(request);
    return response.success == true;
  } catch (e) {
    debugPrint('Cable purchase failed: $e');
    return false;
  }
}

  /// Purchase electricity
  Future<bool> purchaseElectricity(ElectricityPurchaseRequest request) async {
    try {
      final response = await api.purchaseElectricity(request);
      return response.success == true;
    } catch (e) {
      debugPrint('Electricity purchase failed: $e');
      return false;
    }
  }

  /// Verify electricity meter
  Future<Map<String, dynamic>?> verifyElectricityMeter({
    required String meterNumber,
    required String providerId,
    required String amount,
    required String merchantPlan,
  }) async {
    try {
      final response = await api.verifyElectricityMeter(
        meterNumber: meterNumber,
        providerId: providerId,
        amount: amount,
        merchantPlan: merchantPlan,
      );
      
      if (response.success == true) {
        return response.data;
      }
      return null;
    } catch (e) {
      debugPrint('Meter verification failed: $e');
      return null;
    }
  }

  /// Clear all caches (for manual refresh)
  void clearCaches() {
    _airtimeProviders = null;
    _cableProviders = null;
    _electricityProviders = null;
    _dataPlansCache.clear();
    _cablePlansCache.clear();
    cache.clearAirtimeProvidersCache();
    cache.clearCableProvidersCache();
    cache.clearElectricityProvidersCache();
  }

  /// Get provider by code
  BillService? getProviderByCode(String code, {String type = 'airtime'}) {
    List<BillService>? providers;
    
    switch (type.toLowerCase()) {
      case 'airtime':
      case 'data':
        providers = _airtimeProviders;
        break;
      case 'cable':
        providers = _cableProviders;
        break;
      case 'electricity':
        providers = _electricityProviders;
        break;
    }
    
    if (providers == null) return null;

    try {
      return providers.firstWhere((p) => p.code == code);
    } catch (e) {
      return null;
    }
  }

  /// Get provider by enum for electricity
  BillService? getElectricityProviderByEnum(ElectricityProviderEnum provider) {
    if (_electricityProviders == null) return null;
    
    try {
      return _electricityProviders!.firstWhere(
        (p) => p.displayName.toLowerCase().contains(
          provider.title?.toLowerCase().split(' ').first ?? ''
        )
      );
    } catch (e) {
      // Return fallback provider
      return BillService(
        id: provider.name,
        name: provider.title ?? provider.name,
        displayName: provider.title ?? provider.name,
        code: _getElectricityProviderCode(provider),
      );
    }
  }
}