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
import 'package:smile_id/generated/smileid_messages.g.dart';
import 'package:smile_id/smile_id.dart';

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

  Future<void> _quickNavigation() async {
    try {
      final storageService = getIt<StorageService>();

      final timeout = const Duration(seconds: 3);

      final results = await Future.wait([
        storageService.readItem(key: introScreen),
        storageService.readItem(key: currentUser),
      ], eagerError: false)
          .timeout(timeout);

      final isFirstLaunch = results[0] ?? '';
      final hasUser = results[1] ?? '';

      if (!mounted) return;

      final route = isFirstLaunch.isNotEmpty
          ? (hasUser.isNotEmpty ? Routes.welcomeRoute : Routes.signupRoute)
          : Routes.onboardingPageRoute;

      Navigator.pushReplacementNamed(context, route);

      _initializeAfterNavigation();
    } catch (e, stack) {
      debugPrint("❌ Splash failed: $e\n$stack");

      if (e.toString().contains("timeout")) {
      } else if (e.toString().contains("network")) {}

      Navigator.pushReplacementNamed(context, Routes.onboardingPageRoute);
    }
  }

  void _initializeAfterNavigation() {
    final isAndroid = Platform.isAndroid;
    final isPhysicalDevice = !Platform.environment.containsKey('FLUTTER_TEST');

    final criticalDelay = (isAndroid && isPhysicalDevice) ? 200 : 500;
    Future.delayed(Duration(milliseconds: criticalDelay), () async {
      await _initializeCriticalServices();
    });

    final importantDelay = (isAndroid && isPhysicalDevice) ? 500 : 1000;
    Future.delayed(Duration(milliseconds: importantDelay), () async {
      await _initializeImportantServices();
    });

    final optionalDelay = (isAndroid && isPhysicalDevice) ? 1500 : 3000;
    Future.delayed(Duration(milliseconds: optionalDelay), () async {
      await _initializeOptionalServices();
    });
  }

  Future<void> _initializeCriticalServices() async {
    try {
      debugPrint("Initializing critical services...");

      final timeout = const Duration(seconds: 3);

      await getIt<EncryptionService>().initEncryptionService().timeout(timeout);

      debugPrint(" Critical services ready");
    } catch (e) {
      debugPrint(" Critical services failed: $e");

      if (e.toString().contains("timeout")) {}
    }
  }

  Future<void> _initializeImportantServices() async {
    try {
      final timeout = const Duration(seconds: 5);

      // Firebase and notifications
      await FirebaseService.init().timeout(timeout);

      debugPrint("Important services ready");
    } catch (e) {
      debugPrint(" Important services failed: $e");

      if (e.toString().contains("timeout")) {}
    }
  }

  Future<void> _initializeOptionalServices() async {
    try {
      final timeout = const Duration(seconds: 8);

      // SmileID and other optional services with timeout
      await _initializeSmileIDSafely().timeout(timeout);

      debugPrint(" Optional services ready");
    } catch (e) {
      debugPrint(" Optional services failed: $e");

      if (e.toString().contains("timeout")) {}
    }
  }

  Future<void> _initializeSmileIDSafely() async {
    try {
      debugPrint(" Starting SmileID initialization...");

      final partnerId = dotenv.env['PARTNER_ID'];
      final authToken = dotenv.env['AUTH_TOKEN_PROD'];

      if (partnerId == null || authToken == null) {
        debugPrint(" SmileID: Missing env variables, skipping");
        return;
      }

      if (partnerId.isEmpty || authToken.isEmpty) {
        debugPrint(" SmileID: Empty env variables, skipping");
        return;
      }

      final config = FlutterConfig(
        partnerId: partnerId,
        authToken: authToken,
        prodBaseUrl: dotenv.env['PROD_BASE_URL'] ?? '',
        sandboxBaseUrl: dotenv.env['SANDBOX_BASE_URL'] ?? '',
      );

      SmileID.initializeWithConfig(
        config: config,
        useSandbox: false, // Boolean, not string
        enableCrashReporting: false, // Boolean, not string
      );

      debugPrint("✅ SmileID initialized safely");
    } catch (e, stack) {
      if (e.toString().contains("channel-error")) {
        debugPrint(" SmileID: Channel error - skipping initialization");
      } else if (e.toString().contains("PlatformException")) {
        debugPrint("SmileID: Platform exception - skipping initialization");
      } else {
        debugPrint("SmileID failed (non-critical): $e\n$stack");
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
