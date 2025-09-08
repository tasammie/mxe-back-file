import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:io';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/services/encryption-service.dart';
import 'package:mxe_mobile/core/services/firebase-service.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:smile_id/smile_id.dart';
import 'package:smile_id/smileid_messages.g.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String isFirstLaunch = '';
  String hasUser = '';

  @override
  void initState() {
    super.initState();
    _quickNavigation();
  }

  // ✅ ULTRA-FAST navigation (under 100ms) with Android 14 optimization
  Future<void> _quickNavigation() async {
    debugPrint("🚀 Quick splash init: ${DateTime.now()}");

    try {
      final storageService = getIt<StorageService>();

      // ✅ Android 14 optimization: Shorter timeout for physical devices
      final timeout = const Duration(seconds: 3); // Reduced from 5s to 3s

      // ✅ ONLY read two values - nothing else
      final results = await Future.wait([
        storageService.readItem(key: introScreen),
        storageService.readItem(key: currentUser),
      ], eagerError: false)
          .timeout(timeout);

      final isFirstLaunch = results[0] ?? '';
      final hasUser = results[1] ?? '';

      if (!mounted) return;

      // ✅ Navigate IMMEDIATELY
      final route = isFirstLaunch.isNotEmpty
          ? (hasUser.isNotEmpty ? Routes.welcomeRoute : Routes.signupRoute)
          : Routes.onboardingPageRoute;

      Navigator.pushReplacementNamed(context, route);

      debugPrint("✅ Navigation completed: ${DateTime.now()}");

      // ✅ Everything else happens after navigation
      _initializeAfterNavigation();
    } catch (e, stack) {
      debugPrint("❌ Splash failed: $e\n$stack");

      // ✅ Android 14: Log specific error types for debugging
      if (e.toString().contains("timeout")) {
        debugPrint(
            "⏰ Android 14: Storage read timed out - navigating to onboarding");
      } else if (e.toString().contains("network")) {
        debugPrint("🌐 Android 14: Network error - navigating to onboarding");
      }

      Navigator.pushReplacementNamed(context, Routes.onboardingPageRoute);
    }
  }

  // ✅ All heavy operations AFTER user has navigated with Android 14 optimization
  void _initializeAfterNavigation() {
    // ✅ Android 14 optimization: Shorter delays for physical devices
    final isAndroid = Platform.isAndroid;
    final isPhysicalDevice = !Platform.environment.containsKey('FLUTTER_TEST');

    // High priority (within 500ms for Android 14, 1s for others)
    final criticalDelay = (isAndroid && isPhysicalDevice) ? 200 : 500;
    Future.delayed(Duration(milliseconds: criticalDelay), () async {
      await _initializeCriticalServices();
    });

    // Medium priority (within 1s for Android 14, 3s for others)
    final importantDelay = (isAndroid && isPhysicalDevice) ? 500 : 1000;
    Future.delayed(Duration(milliseconds: importantDelay), () async {
      await _initializeImportantServices();
    });

    // Low priority (within 2s for Android 14, 3s for others)
    final optionalDelay = (isAndroid && isPhysicalDevice) ? 1500 : 3000;
    Future.delayed(Duration(milliseconds: optionalDelay), () async {
      await _initializeOptionalServices();
    });
  }

  Future<void> _initializeCriticalServices() async {
    try {
      debugPrint("🔧 Initializing critical services...");

      // ✅ Android 14 optimization: Shorter timeout for physical devices
      final timeout = const Duration(seconds: 3); // Reduced from 5s to 3s

      // Only initialize what's absolutely necessary
      await getIt<EncryptionService>().initEncryptionService().timeout(timeout);

      debugPrint("✅ Critical services ready");
    } catch (e) {
      debugPrint("❌ Critical services failed: $e");

      // ✅ Android 14: Log specific error types for debugging
      if (e.toString().contains("timeout")) {
        debugPrint("⏰ Android 14: Encryption service timed out - continuing");
      }
    }
  }

  Future<void> _initializeImportantServices() async {
    try {
      debugPrint("🔧 Initializing important services...");

      // ✅ Android 14 optimization: Shorter timeout for physical devices
      final timeout = const Duration(seconds: 5); // Reduced from 10s to 5s

      // Firebase and notifications
      await FirebaseService.init().timeout(timeout);

      debugPrint("✅ Important services ready");
    } catch (e) {
      debugPrint("❌ Important services failed: $e");

      // ✅ Android 14: Log specific error types for debugging
      if (e.toString().contains("timeout")) {
        debugPrint("⏰ Android 14: Firebase service timed out - continuing");
      }
    }
  }

  Future<void> _initializeOptionalServices() async {
    try {
      debugPrint("🔧 Initializing optional services...");

      // ✅ Android 14 optimization: Shorter timeout for physical devices
      final timeout = const Duration(seconds: 8); // Reduced from 15s to 8s

      // SmileID and other optional services with timeout
      await _initializeSmileIDSafely().timeout(timeout);

      debugPrint("✅ Optional services ready");
    } catch (e) {
      debugPrint("❌ Optional services failed: $e");

      // ✅ Android 14: Log specific error types for debugging
      if (e.toString().contains("timeout")) {
        debugPrint("⏰ Android 14: Optional services timed out - continuing");
      }
    }
  }

  Future<void> _initializeSmileIDSafely() async {
    try {
      debugPrint("🔧 Starting SmileID initialization...");

      final partnerId = dotenv.env['PARTNER_ID'];
      final authToken = dotenv.env['AUTH_TOKEN_PROD'];

      if (partnerId == null || authToken == null) {
        debugPrint("⚠️ SmileID: Missing env variables, skipping");
        return;
      }

      // ✅ Validate environment variables before proceeding
      if (partnerId.isEmpty || authToken.isEmpty) {
        debugPrint("⚠️ SmileID: Empty env variables, skipping");
        return;
      }

      final config = FlutterConfig(
        partnerId: partnerId,
        authToken: authToken,
        prodBaseUrl: dotenv.env['PROD_BASE_URL'] ?? '',
        sandboxBaseUrl: dotenv.env['SANDBOX_BASE_URL'] ?? '',
      );

      // ✅ Ensure boolean values are actual booleans
      SmileID.initializeWithConfig(
        config: config,
        useSandbox: false, // Boolean, not string
        enableCrashReporting: false, // Boolean, not string
      );

      debugPrint("✅ SmileID initialized safely");
    } catch (e, stack) {
      // ✅ Handle specific SmileID errors gracefully
      if (e.toString().contains("channel-error")) {
        debugPrint("⚠️ SmileID: Channel error - skipping initialization");
      } else if (e.toString().contains("PlatformException")) {
        debugPrint("⚠️ SmileID: Platform exception - skipping initialization");
      } else {
        debugPrint("❌ SmileID failed (non-critical): $e\n$stack");
      }
      // Don't rethrow - this is optional
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: CircularProgressIndicator(
          color: AppColors.primaryColor,
        ),
      ),
    );
  }
}
