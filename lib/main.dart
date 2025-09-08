import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/services/AppSessionManager.dart';
import 'package:mxe_mobile/core/services/firebase-notification.dart';
import 'package:mxe_mobile/core/services/firebase-service.dart';
import 'package:mxe_mobile/core/services/navigation_service.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/router.dart';
import 'package:mxe_mobile/splashScreen.dart';
import 'package:oktoast/oktoast.dart';
import 'firebase_options.dart';
import 'constant/palette.dart';

import 'package:mxe_mobile/core/services/firebase-service.dart' show channel;

String isFirstLaunch = '';
String hasUser = '';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint("🕐 Main function started: ${DateTime.now()}");

  try {
    await dotenv.load(fileName: ".env").timeout(const Duration(seconds: 5));
  } catch (e) {
    // Continue without env vars - app should still work
  }

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  runApp(ProviderScope(child: MyApp()));

  _initializeHeavyOperations();
}

void _initializeHeavyOperations() {
  Future.microtask(() async {
    debugPrint("🔧 Starting background initialization...");

    try {
      dependenciesInjectorSetup();

      try {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          ).timeout(const Duration(seconds: 15));
        } else {
        }
      } catch (e) {
        if (e.toString().contains("duplicate-app")) {
        
        } else {
        }
      }

      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]).timeout(const Duration(seconds: 2));

      await _setupNotifications();
    } catch (e, stack) {
      debugPrint("❌ Background initialization failed: $e\n$stack");
      // Don't crash the app - these are non-critical
    }
  });
}

Future<void> _setupNotifications() async {
  try {

    await Future.wait<void>([
      // Create notification channel with better error handling
      _createNotificationChannel(),

      // Initialize local notifications
      flutterLocalNotificationsPlugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint("📱 Notification tapped: ${response.payload}");
        },
      ),
    ]).timeout(const Duration(seconds: 8));

  } catch (e, stack) {
    debugPrint("❌ Notification setup failed: $e\n$stack");
    // Don't crash the app - notifications are non-critical
  }
}

Future<void> _createNotificationChannel() async {
  try {
    final androidPlugin =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(channel);
    } else {
      debugPrint("⚠️ Android notification plugin not available");
    }
  } catch (e) {
    debugPrint("❌ Failed to create notification channel: $e");
  }
}

class MyApp extends StatefulWidget {
  final bool? loggedIn;
  MyApp({Key? key, this.loggedIn}) : super(key: key);

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  final lifecycleService = getIt<AppSessionManager>();

  @override
  void initState() {
    super.initState();
    // ✅ Keep this lightweight
    lifecycleService.initialize();
  }

  @override
  void dispose() {
    lifecycleService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OKToast(
      child: ScreenUtilInit(
        useInheritedMediaQuery: true,
        designSize: const Size(430, 932),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (child, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            navigatorKey: getIt<NavigationService>().navigatorKey,
            scaffoldMessengerKey: getIt<NavigationService>().snackBarKey,
            theme: ThemeData(
              useMaterial3: false,
              fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
              scaffoldBackgroundColor: white,
              textTheme: Theme.of(context).textTheme.apply(
                    bodyColor: primaryDarkColor,
                    displayColor: primaryDarkColor,
                    fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
                  ),
              colorScheme: ThemeData()
                  .colorScheme
                  .copyWith(primary: AppColors.moderateBlue),
              primaryColor: primaryColor,
              visualDensity: VisualDensity.adaptivePlatformDensity,
            ),
            onGenerateRoute: Routers.generateRoute,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
