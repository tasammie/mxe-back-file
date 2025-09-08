// import 'dart:async';
// import 'dart:io';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:mxe_mobile/core/model/res_model.dart';
// import 'package:mxe_mobile/core/services/firebase-notification.dart';
// import 'package:mxe_mobile/core/services/user.service.dart';
// import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
// import 'package:mxe_mobile/locator.dart';

// class FirebaseService {
//   final FirebaseMessaging _fcm = FirebaseMessaging.instance;
//   final UserService userService = getIt<UserService>();
//   final UserApiService userApi = getIt<UserApiService>();

//   Future<String?> getFCMToken() async {
//     try {
//       final token = await _fcm.getToken();
//       debugPrint("📤 FCM Token Generated: $token");
//       return token;
//     } catch (e) {
//       debugPrint("❌ Error retrieving FCM token: $e");
//       return null;
//     }
//   }

//   /// Handle notification actions
//   void handleNotificationAction(Map<String, dynamic> message) {
//     debugPrint("Notification payload: $message");
//     final action = message["action"]?.toString().toLowerCase();
//     switch (action) {
//       case "logout":
//         debugPrint("Logout action received");
//         // TODO: Implement auto logout
//         break;
//       default:
//         debugPrint("Unhandled notification action: $action");
//     }
//   }

//   /// Register FCM token and send to backend
//   Future<ResModel?> registerToken() async {
//     final token = await getFCMToken();
//     if (token == null) {
//       debugPrint("❌ No FCM token available");
//       return null;
//     }

//     try {
//       debugPrint("📤 Sending FCM token to backend: $token");
//       debugPrint("📤 Token length: ${token.length}");

//       Map<String, dynamic> userData = {
//         "deviceId": token,
//         "allowPushNotifications": true,
//       };

//       final response = await userApi.updateUser(user: userData);
//       debugPrint("✅ Backend response: ${response?.toJson()}");
//       debugPrint("✅ FCM token registered successfully");
//       return response;
//     } catch (e) {
//       debugPrint("❌ Error registering FCM token: $e");
//       return null;
//     }
//   }

//   Future<void> setupNotificationListeners() async {
//     try {
//       if (Platform.isIOS) {
//         await _fcm.requestPermission(alert: true, badge: true, sound: true);
//       }

//       // Handle foreground messages
//       FirebaseMessaging.onMessage.listen((message) async {
//         debugPrint("🔥🔥🔥 FOREGROUND MESSAGE RECEIVED 🔥🔥🔥");
//         debugPrint("🔥 Full message: ${message.toMap()}");
//         debugPrint("🔥 Notification title: ${message.notification?.title}");
//         debugPrint("🔥 Notification body: ${message.notification?.body}");
//         debugPrint("🔥 Data payload: ${message.data}");
//         debugPrint("🔥🔥🔥 END MESSAGE DEBUG 🔥🔥🔥");

//         // Handle notification actions
//         final data = message.data;
//         if (data["action"]?.toString().toLowerCase() == "logout") {
//           // TODO: Handle logout
//         }

//         // Update user data
//         try {
//           await userApi.getUserDetails();
//         } catch (e) {
//           debugPrint("❌ Error updating user details: $e");
//         }

//         // Show local notification in foreground
//         final notification = message.notification;
//         if (notification != null) {
//           try {
//             await flutterLocalNotificationsPlugin.show(
//               notification.hashCode,
//               notification.title,
//               notification.body,
//               NotificationDetails(
//                 android: AndroidNotificationDetails(
//                   channel.id,
//                   channel.name,
//                   icon: '@mipmap/ic_launcher',
//                   importance: Importance.max,
//                   priority: Priority.high,
//                   showWhen: true,
//                   when: DateTime.now().millisecondsSinceEpoch,
//                   enableVibration: true,
//                   playSound: true,
//                 ),
//               ),
//             );
//             debugPrint("✅ Local notification shown successfully");
//           } catch (e) {
//             debugPrint("❌ Error showing local notification: $e");
//           }
//         }
//       });

//       // Handle app opened from notification
//       _fcm.getInitialMessage().then((message) {
//         debugPrint("🔥 INITIAL MESSAGE: ${message?.toMap()}");
//         if (message != null) handleNotificationAction(message.data);
//       });

//       // Handle notification tap when app is in background
//       FirebaseMessaging.onMessageOpenedApp.listen((message) {
//         debugPrint("🔥 OPENED APP MESSAGE: ${message.toMap()}");
//         handleNotificationAction(message.data);
//       });

//     } catch (e) {
//       debugPrint("❌ Error setting up notification listeners: $e");
//     }
//   }

//   /// Background initializer to be called after UI is rendered
//   void backgroundInitialize() {
//     Future.microtask(() {
//       unawaited(setupNotificationListeners());
//       unawaited(registerToken());
//     });
//   }
// }

// import 'dart:async';
// import 'dart:io';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:mxe_mobile/core/model/res_model.dart';
// import 'package:mxe_mobile/core/services/user.service.dart';
// import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
// import 'package:mxe_mobile/locator.dart';

// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//     FlutterLocalNotificationsPlugin();

// const AndroidNotificationChannel channel = AndroidNotificationChannel(
//   'high_importance_channel',
//   'High Importance Notifications',
//   description: 'This channel is used for important notifications.',
//   importance: Importance.max,
// );

// class FirebaseService {
//   final FirebaseMessaging _fcm = FirebaseMessaging.instance;
//   final UserService userService = getIt<UserService>();
//   final UserApiService userApi = getIt<UserApiService>();

//   /// Init Firebase + listeners

//   static Future<void> init() async {
//     debugPrint("🛠 Initializing FirebaseService...");

//     // Ask permission on iOS
//     if (Platform.isIOS) {
//       final settings = await FirebaseMessaging.instance.requestPermission(
//         alert: true,
//         badge: true,
//         sound: true,
//       );
//       debugPrint(
//           "🔐 iOS Notification Permission: ${settings.authorizationStatus}");
//     }

//     // Background handler
//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

//     // ✅ Use the instance you declared
//     final firebaseService = FirebaseService();
//     await firebaseService.setupNotificationListeners();
//     await firebaseService.registerToken();

//     debugPrint("✅ FirebaseService initialized");
//   }

//   /// Handle messages when app is killed
//   static Future<void> _firebaseMessagingBackgroundHandler(
//       RemoteMessage message) async {
//     await Firebase.initializeApp();
//     debugPrint("📩 Background message received: ${message.messageId}");
//   }

//   Future<String?> getFCMToken() async {
//     try {
//       final token = await _fcm.getToken();
//       debugPrint("📤 FCM Token: $token");
//       return token;
//     } catch (e) {
//       debugPrint("❌ Error getting FCM token: $e");
//       return null;
//     }
//   }

//   Future<ResModel?> registerToken() async {
//     final token = await getFCMToken();
//     if (token == null) return null;

//     try {
//       final response = await userApi.updateUser(user: {
//         "deviceId": token,
//         "allowPushNotifications": true,
//       });
//       debugPrint("✅ Registered FCM token: ${response?.toJson()}");
//       return response;
//     } catch (e) {
//       debugPrint("❌ Error registering FCM token: $e");
//       return null;
//     }
//   }

//   Future<void> setupNotificationListeners() async {
//     FirebaseMessaging.onMessage.listen((message) async {
//       debugPrint("🔥 Foreground message: ${message.toMap()}");

//       final notification = message.notification;
//       final data = message.data;

//       // Show local notification even for data-only messages

//       if (notification != null) {
//         await flutterLocalNotificationsPlugin.show(
//           notification.hashCode,
//           notification.title,
//           notification.body,
//           NotificationDetails(
//             android: AndroidNotificationDetails(
//               channel.id,
//               channel.name,
//               // icon: '@mipmap/ic_launcher',
//               largeIcon: const DrawableResourceAndroidBitmap('notif_icon'),
//               styleInformation: const BigPictureStyleInformation(
//                 DrawableResourceAndroidBitmap('notif_icon'),
//               ),
//               importance: Importance.max, // ensures heads-up banner
//               priority: Priority.high, // needed for visibility
//               showWhen: true,
//               when: DateTime.now().millisecondsSinceEpoch,
//               enableVibration: true,
//               playSound: true,
//             ),
//           ),
//         );
//       }

//       // await flutterLocalNotificationsPlugin.show(
//       //   notification?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
//       //   notification?.title ?? data['title'],
//       //   notification?.body ?? data['body'],
//       //   NotificationDetails(
//       //     android: AndroidNotificationDetails(
//       //       channel.id,
//       //       channel.name,
//       //       icon: '@mipmap/ic_launcher',
//       //       importance: Importance.max,
//       //       priority: Priority.high,
//       //     ),
//       //   ),
//       // );

//       if (data["action"]?.toLowerCase() == "logout") {
//         // TODO: Handle logout
//         debugPrint("🔐 Logout action from FCM");
//       }

//       try {
//         await userApi.getUserDetails();
//       } catch (e) {
//         debugPrint("❌ Error updating user details: $e");
//       }
//     });

//     FirebaseMessaging.onMessageOpenedApp.listen((message) {
//       debugPrint("📲 Notification opened app: ${message.toMap()}");
//       handleNotificationAction(message.data);
//     });

//     _fcm.getInitialMessage().then((message) {
//       if (message != null) {
//         debugPrint("🟡 App opened from terminated state via FCM");
//         handleNotificationAction(message.data);
//       }
//     });
//   }

//   void handleNotificationAction(Map<String, dynamic> message) {
//     final action = message["action"]?.toString().toLowerCase();
//     switch (action) {
//       case "logout":
//         debugPrint("🔐 Received logout action");
//         // TODO: implement logout
//         break;
//       default:
//         debugPrint("📦 Unhandled FCM action: $action");
//     }
//   }
// }

// CURRENT WORKING VERSION OF FIREBASE SERVICE////////
// CURRENT WORKING VERSION OF FIREBASE SERVICE////////
// CURRENT WORKING VERSION OF FIREBASE SERVICE////////
// CURRENT WORKING VERSION OF FIREBASE SERVICE////////

// import 'dart:async';
// import 'dart:io';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:mxe_mobile/core/model/res_model.dart';
// import 'package:mxe_mobile/core/services/user.service.dart';
// import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
// import 'package:mxe_mobile/locator.dart';

// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//     FlutterLocalNotificationsPlugin();

// const AndroidNotificationChannel channel = AndroidNotificationChannel(
//   'high_importance_channel',
//   'High Importance Notifications',
//   description: 'This channel is used for important notifications.',
//   importance: Importance.max,
// );

// class FirebaseService {
//   final FirebaseMessaging _fcm = FirebaseMessaging.instance;
//   final UserService userService = getIt<UserService>();
//   final UserApiService userApi = getIt<UserApiService>();

//   static bool _isInitialized = false;
//   static final Completer<void> _initCompleter = Completer<void>();

//   /// Lazy initialization - only runs once
//   static Future<void> init() async {
//     if (_isInitialized) {
//       await _initCompleter.future;
//       return;
//     }

//     debugPrint("🛠 Initializing FirebaseService...");

//     try {
//       // Wait for Firebase to be ready (from main.dart background init)
//       await _waitForFirebase();

//       // Request permissions
//       await _requestPermissions();

//       // Set background handler
//       FirebaseMessaging.onBackgroundMessage(
//           _firebaseMessagingBackgroundHandler);

//       // Create instance and setup
//       final firebaseService = FirebaseService();
//       await firebaseService._setupListeners();
//       await firebaseService.registerToken();

//       _isInitialized = true;
//       if (!_initCompleter.isCompleted) {
//         _initCompleter.complete();
//       }

//       debugPrint("✅ FirebaseService initialized");
//     } catch (e, stack) {
//       debugPrint("❌ FirebaseService init failed: $e\n$stack");
//       if (!_initCompleter.isCompleted) {
//         _initCompleter.completeError(e, stack);
//       }
//     }
//   }

//   /// Wait for Firebase to be initialized from main.dart
//   static Future<void> _waitForFirebase() async {
//     int attempts = 0;
//     while (attempts < 30) {
//       // 30 seconds max wait
//       try {
//         // Try to access Firebase - will throw if not initialized
//         await FirebaseMessaging.instance.getToken();
//         return;
//       } catch (e) {
//         if (attempts < 29) {
//           await Future.delayed(const Duration(seconds: 1));
//           attempts++;
//         } else {
//           throw Exception("Firebase not initialized after 30 seconds");
//         }
//       }
//     }
//   }

//   /// Request notification permissions
//   static Future<void> _requestPermissions() async {
//     final messaging = FirebaseMessaging.instance;

//     final settings = await messaging.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//       carPlay: false,
//       criticalAlert: false,
//       provisional: false,
//     );

//     debugPrint("🔐 Notification Permission: ${settings.authorizationStatus}");

//     if (settings.authorizationStatus == AuthorizationStatus.denied) {
//       debugPrint("❌ Notification permissions denied by user");
//       return;
//     }
//   }

//   /// Background message handler
//   static Future<void> _firebaseMessagingBackgroundHandler(
//       RemoteMessage message) async {
//     // Firebase should already be initialized by main.dart background thread
//     debugPrint("📩 Background message: ${message.messageId}");
//   }

//   Future<String?> getFCMToken() async {
//     try {
//       if (Platform.isIOS) {
//         await _fcm.getAPNSToken();
//       }

//       final token = await _fcm.getToken();
//       debugPrint("📤 FCM Token: $token");
//       return token;
//     } catch (e) {
//       debugPrint("❌ Error getting FCM token: $e");
//       return null;
//     }
//   }

//   Future<ResModel?> registerToken() async {
//     final token = await getFCMToken();
//     if (token == null) {
//       debugPrint("❌ No FCM token available");
//       return null;
//     }

//     try {
//       final response = await userApi.updateUser(user: {
//         "deviceId": token,
//         "allowPushNotifications": true,
//       });
//       debugPrint("✅ Registered FCM token: ${response?.toJson()}");
//       return response;
//     } catch (e) {
//       debugPrint("❌ Error registering FCM token: $e");
//       return null;
//     }
//   }

//   Future<void> _setupListeners() async {
//     debugPrint("🔔 Setting up notification listeners...");

//     // Foreground messages
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
//       debugPrint("🔥 Foreground message: ${message.messageId}");
//       await _showLocalNotification(message);

//       if (message.data["action"]?.toLowerCase() == "logout") {
//         debugPrint("🔐 Logout action from FCM");
//         // TODO: Handle logout
//       }

//       try {
//         await userApi.getUserDetails();
//       } catch (e) {
//         debugPrint("❌ Error updating user details: $e");
//       }
//     });

//     // App opened from notification
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       debugPrint("📲 Notification opened app: ${message.messageId}");
//       _handleNotificationAction(message.data);
//     });

//     // App launched from notification
//     final initialMessage = await _fcm.getInitialMessage();
//     if (initialMessage != null) {
//       debugPrint("🟡 App opened from terminated state");
//       _handleNotificationAction(initialMessage.data);
//     }
//   }

//   Future<void> _showLocalNotification(RemoteMessage message) async {
//     try {
//       final notification = message.notification;
//       final title =
//           notification?.title ?? message.data['title'] ?? 'New Notification';
//       final body = notification?.body ??
//           message.data['body'] ??
//           'You have a new message';

//       debugPrint("📱 Showing notification: $title - $body");

//       await flutterLocalNotificationsPlugin.show(
//         message.hashCode,
//         title,
//         body,
//         NotificationDetails(
//           android: AndroidNotificationDetails(
//             channel.id,
//             channel.name,
//             channelDescription: channel.description,
//             importance: Importance.max,
//             priority: Priority.high,
//             showWhen: true,
//             enableVibration: true,
//             playSound: true,
//             icon: '@mipmap/ic_launcher',
//             largeIcon: const DrawableResourceAndroidBitmap('notif_icon'),
//             styleInformation: const BigPictureStyleInformation(
//               DrawableResourceAndroidBitmap('notif_icon'),
//             ),
//           ),
//           iOS: const DarwinNotificationDetails(
//             presentAlert: true,
//             presentBadge: true,
//             presentSound: true,
//           ),
//         ),
//       );

//       debugPrint("✅ Local notification shown");
//     } catch (e, stack) {
//       debugPrint("❌ Error showing notification: $e\n$stack");
//     }
//   }

//   void _handleNotificationAction(Map<String, dynamic> data) {
//     final action = data["action"]?.toString().toLowerCase();
//     switch (action) {
//       case "logout":
//         debugPrint("🔐 Logout action received");
//         // TODO: implement logout
//         break;
//       default:
//         debugPrint("📦 Unhandled action: $action");
//     }
//   }

//   /// Test notification
//   Future<void> showTestNotification() async {
//     try {
//       await flutterLocalNotificationsPlugin.show(
//         999,
//         'Test Notification',
//         'Testing notification system',
//         NotificationDetails(
//           android: AndroidNotificationDetails(
//             channel.id,
//             channel.name,
//             importance: Importance.max,
//             priority: Priority.high,
//             icon: '@mipmap/ic_launcher',
//             largeIcon: const DrawableResourceAndroidBitmap('notif_icon'),
//             styleInformation: const BigPictureStyleInformation(
//               DrawableResourceAndroidBitmap('notif_icon'),
//             ),
//           ),
//         ),
//       );
//       debugPrint("✅ Test notification sent");
//     } catch (e) {
//       debugPrint("❌ Test notification failed: $e");
//     }
//   }
// }

// CURRENT APPROACH VERSION OF FIREBASE SERVICE////////
// CURRENT APPROACH VERSION OF FIREBASE SERVICE////////
// CURRENT APPROACH VERSION OF FIREBASE SERVICE////////
// CURRENT APPROACH VERSION OF FIREBASE SERVICE////////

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
        debugPrint("ℹ️ Firebase duplicate app - service already initialized");
      } else if (e.toString().contains("timeout")) {
        debugPrint(
            "⏰ Firebase initialization timeout - continuing without Firebase");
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
      debugPrint("🔔 Notifications: ${settings.authorizationStatus}");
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
    // ❌ Don't register token here - wait for user authentication
    // await firebaseService.registerToken();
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
