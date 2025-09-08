import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/services/navigation_service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';

class AppSessionManager with WidgetsBindingObserver {
  Timer? inactivityTimer;
  DateTime? backgroundTime;
  bool isAppLocked = false;
  bool userIsAuthenticated = false;

  void initialize() {
    WidgetsBinding.instance.addObserver(this);
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    inactivityTimer?.cancel();
  }

  void setAuthenticated(bool authenticated) {
    userIsAuthenticated = authenticated;
    if (authenticated) isAppLocked = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!userIsAuthenticated) return;

    switch (state) {
      case AppLifecycleState.paused:
        backgroundTime = DateTime.now();
        break;
      case AppLifecycleState.resumed:
        if (backgroundTime != null) {
          final timeInBackground = DateTime.now().difference(backgroundTime!);
          if (timeInBackground.inMinutes >= 10 && !isAppLocked) {
            lockApp();
          }
          backgroundTime = null;
        }
        break;
      default:
        break;
    }
  }

  void lockApp() {
    isAppLocked = true;
    getIt<NavigationService>().navigateTo(Routes.welcomeRoute);
  }

  void unlockApp() => isAppLocked = false;
  bool get isLocked => isAppLocked;
}