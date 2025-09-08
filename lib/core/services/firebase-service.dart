
import 'dart:async';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/services/user.service.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  description: 'This channel is used for important notifications.',
  importance: Importance.max,
);

class FirebaseService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final UserService userService = getIt<UserService>();
  final UserApiService userApi = getIt<UserApiService>();
  final StorageService storageService = getIt<StorageService>();

  static bool _isInitialized = false;
  static final Completer<void> _initCompleter = Completer<void>();

  /// Lazy initialization - only runs once
  static Future<void> init() async {
    if (_isInitialized) {
      await _initCompleter.future;
      return;
    }

    try {
      debugPrint("🔥 Firebase service init...");

      // ✅ Check if Firebase is already initialized with timeout
      if (Firebase.apps.isEmpty) {
        debugPrint("⚠️ Firebase not initialized yet, waiting...");
        // Wait for main.dart to initialize Firebase with timeout
        await Future.delayed(Duration(seconds: 1))
            .timeout(const Duration(seconds: 10));

        if (Firebase.apps.isEmpty) {
          debugPrint("❌ Firebase still not initialized after timeout");
          // Don't throw - just skip Firebase setup
          _isInitialized = true;
          if (!_initCompleter.isCompleted) {
            _initCompleter.complete();
          }
          return;
        }
      }

      // ✅ Setup Firebase messaging with timeout
      await _setupFirebaseMessaging().timeout(const Duration(seconds: 10));

      _isInitialized = true;
      if (!_initCompleter.isCompleted) {
        _initCompleter.complete();
      }

      debugPrint("✅ Firebase service ready");
    } catch (e, stack) {
      debugPrint("❌ Firebase service failed: $e\n$stack");

      // ✅ Handle specific Firebase errors gracefully
      if (e.toString().contains("duplicate-app")) {
      } else if (e.toString().contains("timeout")) {
      
      } else {
        debugPrint("❌ Unknown Firebase error - continuing without Firebase");
      }

      // Mark as initialized even if failed to prevent hanging
      _isInitialized = true;
      if (!_initCompleter.isCompleted) {
        _initCompleter.complete();
      }
    }
  }

  static Future<void> _setupFirebaseMessaging() async {
    // Lightweight Firebase messaging setup
    final messaging = FirebaseMessaging.instance;

    // Request permissions without blocking
    messaging.requestPermission().then((settings) {
    }).catchError((e) {
      debugPrint("❌ Permission request failed: $e");
    });

    // Get token in background
    messaging.getToken().then((token) {
      debugPrint("📱 FCM Token ready");
    }).catchError((e) {
      debugPrint("❌ FCM token failed: $e");
    });

    // ✅ Setup notification listeners only (don't register token yet)
    final firebaseService = FirebaseService();
    await firebaseService._setupListeners();
   
  }

  /// Background message handler
  static Future<void> _firebaseMessagingBackgroundHandler(
      RemoteMessage message) async {
    // Firebase should already be initialized by main.dart background thread
    debugPrint("📩 Background message: ${message.messageId}");
  }

  Future<String?> getFCMToken() async {
    try {
      if (Platform.isIOS) {
        await _fcm.getAPNSToken();
      }

      final token = await _fcm.getToken();
      debugPrint("📤 FCM Token: $token");
      return token;
    } catch (e) {
      debugPrint("❌ Error getting FCM token: $e");
      return null;
    }
  }

  Future<ResModel?> registerToken() async {
    final token = await getFCMToken();
    if (token == null) {
      debugPrint("❌ No FCM token available");
      return null;
    }

    try {
      // Get user ID from storage
      final userId = await storageService.readItem(key: 'userID');
      if (userId == null || userId.isEmpty) {
        debugPrint("❌ No user ID available for FCM token registration");
        return null;
      }

      debugPrint("🔔 Registering FCM token for user: $userId");

      final response = await userApi.updateUser(user: {
        "deviceId": token,
        "allowPushNotifications": true,
      });

      if (response?.success == true) {
        debugPrint("✅ FCM token registered successfully with backend");
      } else {
        debugPrint("⚠️ FCM token registration response: ${response?.message}");
      }

      return response;
    } catch (e) {
      debugPrint("❌ Error registering FCM token: $e");
      return null;
    }
  }

  Future<void> _setupListeners() async {
    debugPrint("🔔 Setting up notification listeners...");

    // Set background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint("🔥 Foreground message: ${message.messageId}");
      await _showLocalNotification(message);

      if (message.data["action"]?.toLowerCase() == "logout") {
        debugPrint("🔐 Logout action from FCM");
        // TODO: Handle logout
      }

      try {
        await userApi.getUserDetails();
      } catch (e) {
        debugPrint("❌ Error updating user details: $e");
      }
    });

    // App opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint("📲 Notification opened app: ${message.messageId}");
      _handleNotificationAction(message.data);
    });

    // App launched from notification
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      debugPrint("🟡 App opened from terminated state");
      _handleNotificationAction(initialMessage.data);
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    try {
      final notification = message.notification;
      final title =
          notification?.title ?? message.data['title'] ?? 'New Notification';
      final body = notification?.body ??
          message.data['body'] ??
          'You have a new message';

      debugPrint("📱 Showing notification: $title - $body");

      await flutterLocalNotificationsPlugin.show(
        message.hashCode,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: Importance.max,
            priority: Priority.high,
            showWhen: true,
            enableVibration: true,
            playSound: true,
            icon: '@mipmap/ic_launcher',
            // ✅ Simplified notification styling
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );

      debugPrint("✅ Local notification shown");
    } catch (e, stack) {
      debugPrint("❌ Error showing notification: $e\n$stack");
    }
  }

  void _handleNotificationAction(Map<String, dynamic> data) {
    final action = data["action"]?.toString().toLowerCase();
    switch (action) {
      case "logout":
        debugPrint("🔐 Logout action received");
        // TODO: implement logout
        break;
      default:
        debugPrint("📦 Unhandled action: $action");
    }
  }

  /// Test notification
  Future<void> showTestNotification() async {
    try {
      debugPrint("🧪 Testing notification system...");

      await flutterLocalNotificationsPlugin.show(
        999,
        'Test Notification',
        'Testing notification system - ${DateTime.now().toString()}',
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            enableVibration: true,
            playSound: true,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );

      debugPrint("✅ Test notification sent successfully");
    } catch (e, stack) {
      debugPrint("❌ Test notification failed: $e\n$stack");
    }
  }

  /// Manually trigger FCM token registration (for testing)
  Future<void> triggerTokenRegistration() async {
    try {
      debugPrint("🔔 Manually triggering FCM token registration...");
      await registerToken();
    } catch (e) {
      debugPrint("❌ Manual token registration failed: $e");
    }
  }

  /// Check if notifications are working
  Future<bool> checkNotificationStatus() async {
    try {
      debugPrint("🔍 Checking notification status...");

      // Check if channel exists
      final androidPlugin =
          flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (androidPlugin != null) {
        final channels = await androidPlugin.getNotificationChannels();
        final hasChannel = channels?.any((c) => c.id == channel.id) ?? false;
        debugPrint("📱 Notification channel exists: $hasChannel");
        return hasChannel;
      }

      return false;
    } catch (e) {
      debugPrint("❌ Error checking notification status: $e");
      return false;
    }
  }
}
