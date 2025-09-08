import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/services/app-settings.dart';
import 'package:mxe_mobile/core/services/biometrics-service.dart';
import 'package:mxe_mobile/core/services/encryption-service.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/utils/network_exception.dart';
import '../core/services/storage-service.dart';
import '../core/services/user.service.dart';

/// Initialization status for tracking progress
enum InitializationStatus { notStarted, inProgress, completed, failed }

/// Result of an initialization operation
class InitOperationResult {
  final String operationName;
  final bool success;
  final int durationMs;
  final String? error;

  const InitOperationResult({
    required this.operationName,
    required this.success,
    required this.durationMs,
    this.error,
  });

  @override
  String toString() =>
      '$operationName: ${success ? "SUCCESS" : "FAILED"} (${durationMs}ms)${error != null ? " - $error" : ""}';
}

class Initializer extends ChangeNotifier {
  final UserService userService = getIt<UserService>();
  final StorageService storageService = getIt<StorageService>();
  final UserApiService userApi = getIt<UserApiService>();

  // State management
  InitializationStatus _status = InitializationStatus.notStarted;
  final List<InitOperationResult> _operationResults = [];
  final List<StreamSubscription> _subscriptions = [];
  bool _disposed = false;

  String? hasOpenedAppBefore;
  bool get hasSeenOnBoarding =>
      hasOpenedAppBefore != null && hasOpenedAppBefore!.isNotEmpty;

  InitializationStatus get status => _status;
  List<InitOperationResult> get operationResults =>
      List.unmodifiable(_operationResults);
  bool get isCompleted => _status == InitializationStatus.completed;
  bool get isInProgress => _status == InitializationStatus.inProgress;

  /// Load onboarding info - critical for navigation
  Future<void> initOnBoardingInfo() async {
    if (_disposed) return;

    try {
      hasOpenedAppBefore = await storageService
          .readItem(key: introScreen)
          .timeout(const Duration(seconds: 5));
      debugPrint("✅ Onboarding status: $hasOpenedAppBefore");
      if (!_disposed) notifyListeners();
    } catch (e, stack) {
      debugPrint("❌ Failed to read onboarding info: $e\n$stack");
      rethrow;
    }
  }

  /// ✅ FIXED: Lightweight initialization that doesn't block
  Future<void> init() async {
    if (_status != InitializationStatus.notStarted || _disposed) return;

    _status = InitializationStatus.inProgress;
    notifyListeners();

    // Run initialization but don't await it - truly non-blocking
    _performInitialization().then((_) {
      if (!_disposed) {
        _status = InitializationStatus.completed;
        notifyListeners();
        debugPrint("✅ All initialization completed successfully");
      }
    }).catchError((e, stack) {
      if (!_disposed) {
        _status = InitializationStatus.failed;
        notifyListeners();
      }
      debugPrint("❌ Initialization failed: $e\n$stack");
    });
  }

  /// Main initialization logic with proper error boundaries
  Future<void> _performInitialization() async {
    // ✅ Run critical services first (fast)
    await _initializeCriticalServices();

    // ✅ Then optional services (can be slower)
    await _initializeOptionalServices();
  }

  /// Initialize services critical for app function
  Future<void> _initializeCriticalServices() async {
    final criticalServices = [
      _createServiceInitializer(
        'Encryption Service',
        () => getIt<EncryptionService>().initEncryptionService(),
        isCritical: true,
        timeout: Duration(seconds: 2), // Fast timeout for critical services
      ),
      _createServiceInitializer(
        'App Settings',
        () => getIt<AppSettings>().readAppSettings(),
        isCritical: true,
        timeout: Duration(seconds: 2),
      ),
      _createServiceInitializer(
        'Cached User Data',
        () => _checkForCachedUserData(),
        isCritical: true,
        timeout: Duration(seconds: 3),
      ),
    ];

    // Wait for all critical services - if any fail, the app can't function properly
    await Future.wait(criticalServices);
  }

  /// Initialize optional services that can fail without breaking the app
  Future<void> _initializeOptionalServices() async {
    // Biometrics is optional - don't wait for it
    _createServiceInitializer(
      'Biometrics Support',
      () => getIt<BioMetricsService>().checkSupport(),
      isCritical: false,
      timeout: Duration(seconds: 5),
    );

    // Add other optional services here
    // _initializePushNotifications();
    // _initializeAnalytics();
  }

  /// ✅ FIXED: Generic service initializer with timeout
  Future<void> _createServiceInitializer(
    String serviceName,
    Future<dynamic> Function() serviceInit, {
    required bool isCritical,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (_disposed) return;

    final stopwatch = Stopwatch()..start();

    try {
      // ✅ Add timeout to prevent hanging
      await serviceInit().timeout(timeout);

      final result = InitOperationResult(
        operationName: serviceName,
        success: true,
        durationMs: stopwatch.elapsedMilliseconds,
      );

      _recordOperationResult(result);
      debugPrint(
          "✅ $serviceName completed in ${stopwatch.elapsedMilliseconds}ms");
    } catch (e, stackTrace) {
      final result = InitOperationResult(
        operationName: serviceName,
        success: false,
        durationMs: stopwatch.elapsedMilliseconds,
        error: e.toString(),
      );

      _recordOperationResult(result);
      debugPrint(
          "❌ $serviceName failed in ${stopwatch.elapsedMilliseconds}ms: $e");

      // Critical services must succeed
      if (isCritical) {
        rethrow;
      }

      // Optional services can fail silently but should be logged
      // In production, send to error monitoring
    } finally {
      stopwatch.stop();
    }
  }

  /// Record operation result safely
  void _recordOperationResult(InitOperationResult result) {
    if (!_disposed) {
      _operationResults.add(result);
    }
  }

  /// ✅ FIXED: Load cached user data with timeout
  Future<void> _checkForCachedUserData() async {
    // Add timeout to prevent hanging on slow storage
    final futures = await Future.wait([
      storageService.readItem(key: currentUser),
      storageService.readItem(key: token),
    ]).timeout(const Duration(seconds: 5));

    final userValue = futures[0];
    final tokenValue = futures[1];

    if (userValue?.isNotEmpty == true && tokenValue?.isNotEmpty == true) {
      await userService.initUserFromLocal();
      debugPrint("✅ Loaded cached user successfully");
    } else {
      debugPrint("ℹ️ No cached user data found - user not authenticated");
    }
  }

  /// Load remote user data with network error handling
  Future<void> initialCalls() async {
    if (_disposed) return;

    try {
      final tokenValue = await storageService.readItem(key: token);
      if (tokenValue?.isNotEmpty != true) {
        debugPrint("ℹ️ No auth token found, skipping remote user fetch");
        return;
      }

      debugPrint("📤 Loading remote user data...");

      // Load local user data (synchronous)
      await userService.getLocalUser();

      // Load remote user data (async) with timeout
      await userApi.getUserDetails().timeout(const Duration(seconds: 15));

      debugPrint("✅ Remote user data loaded successfully");
    } on DioException catch (e) {
      final errorMsg = getErrorFromDio(e);
      debugPrint("❌ Network error loading user data: $errorMsg");

      // Handle specific error cases
      if (e.response?.statusCode == 401) {
        debugPrint("🔒 Authentication token expired");
      }

      rethrow;
    } catch (e, stack) {
      debugPrint("❌ Unexpected error loading user data: $e\n$stack");
      rethrow;
    }
  }

  /// Get remote user data independently
  Future<void> getRemoteUserData() async {
    if (_disposed) return;

    try {
      final result =
          await userApi.getUserDetails().timeout(const Duration(seconds: 15));
      debugPrint("✅ Remote user data fetched: $result");
    } on DioException catch (e) {
      debugPrint("❌ Network error fetching user: ${getErrorFromDio(e)}");
      rethrow;
    } catch (e, stack) {
      debugPrint("❌ Error fetching user data: $e\n$stack");
      rethrow;
    }
  }

  /// Get initialization performance metrics
  Map<String, dynamic> getPerformanceMetrics() {
    return {
      'status': _status.toString(),
      'totalOperations': _operationResults.length,
      'successfulOperations': _operationResults.where((r) => r.success).length,
      'failedOperations': _operationResults.where((r) => !r.success).length,
      'totalDuration':
          _operationResults.fold<int>(0, (sum, r) => sum + r.durationMs),
      'operations': _operationResults.map((r) => r.toString()).toList(),
    };
  }

  /// Force retry failed initialization
  Future<void> retry() async {
    if (_disposed) return;

    _status = InitializationStatus.notStarted;
    _operationResults.clear();
    notifyListeners();

    await init();
  }

  /// Clean up resources
  @override
  void dispose() {
    _disposed = true;

    // Cancel any ongoing subscriptions
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();

    super.dispose();
  }
}
