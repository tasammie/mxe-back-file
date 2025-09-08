

import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/model/on-device-auth-info.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/services/AppSessionManager.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/biometrics-service.dart';
import 'package:mxe_mobile/core/services/biometric-auth-controller.dart';
import 'package:mxe_mobile/core/services/encryption-service.dart';
import 'package:mxe_mobile/core/services/firebase-social-service.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/core/services/web-services/auth.api.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/utils/initializer.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/widgets/toast.dart';

import '../../../core/model/request/auth.dart';
import 'dart:async';

class LoginViewModel extends BaseViewModel {
  final auth = getIt<AuthenticationApiService>();
  final authRepo = getIt<AuthenticationRepository>();
  final userApiService = getIt<UserApiService>();
  final storageService = getIt<StorageService>();

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController pinController = TextEditingController();

  String? _email;
  String? _password;
  String? phoneNo;
  String? otp;
  bool error = false;
  String? errorMessage_ = "";
  bool obscurePassword = true;
  bool _notificationsEnabled = false;

  num noOfAttempts = 5;

  LoginViewModel() {
    emailController.text = appCache.cachedAuthInfo?.email ?? "";
    _email = emailController.text;
  }

  // ✅ Enhanced phone validation
  bool get hasPhone {
    if (phoneNo == null || phoneNo!.isEmpty) return false;

    final digitsOnly = phoneNo!.replaceAll(RegExp(r'\D'), '');

    // Nigerian phone number validation
    if (digitsOnly.length == 11 && digitsOnly.startsWith('0')) {
      return true;
    }

    // Also accept 10-digit format (without leading 0)
    if (digitsOnly.length == 10) {
      return true;
    }

    return false;
  }

  bool get hasEmail => _email.hasValue;
  bool get hasPassword => _password.hasValue;
  bool get hasOTP => otp.hasValue && otp!.length >= 4;
  String? get password => _password;

  bool get notificationsEnabled => _notificationsEnabled;

  Future<void> setNotificationPermission(bool value) async {
    await getIt<StorageService>()
        .storeItem(key: "notifications_enabled", value: value.toString());

    notifyListeners();
  }

  // === Setters ===
  set email(String? val) => {_email = val?.trim(), notifyListeners()};
  set password(String? val) => {_password = val?.trim(), notifyListeners()};

  setPhoneNo(String? val) {
    if (val == null || val.isEmpty) {
      phoneNo = null;
      notifyListeners();
      return;
    }

    String cleaned = val.replaceAll(RegExp(r'\D'), '');

    // Handle different input formats
    if (cleaned.length == 10 && !cleaned.startsWith('0')) {
      cleaned = '0$cleaned'; // Add leading 0
    }

    // Limit to 11 digits max
    if (cleaned.length > 11) {
      cleaned = cleaned.substring(0, 11);
    }

    phoneNo = cleaned;
    authRepo.phone = phoneNo;

    debugPrint("📱 Phone set to: $phoneNo");
    notifyListeners();
  }

  void setError({String? err}) {
   

    // Decrease the retry count
    userService.decreasePasswordRetries();

  

    if (userService.passwordRetries > 0) {
      error = true;
      errorMessage_ = err ??
          "Incorrect PIN. You have ${userService.passwordRetries} attempts left";
     
    } else {
      navigationService.navigateToReplace(Routes.lockPageRoute);
    }
    notifyListeners();
  }

  void reverseError() {
    error = false;
    pinController.clear();
    notifyListeners();
  }

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  bool get isValidInput =>
      _email.hasValue && _email!.contains("@") && _password.hasValue;

  void showValidationMessage() {
    if (!_email.hasValue || !_email!.contains("@")) {
      showCustomToast("Please enter a valid email.");
    } else if (!_password.hasValue) {
      showCustomToast("Please enter your password.");
    }
  }

  Future<void> login() async {
    if (!hasPhone) {
      showCustomToast("Please enter a valid phone number");
      return;
    }

    dropKeyboard();
    startLoader();

    try {
      debugPrint("🔄 Starting login for: $phoneNo");

      final response = await auth
          .login(phoneNo: phoneNo)
          .timeout(const Duration(seconds: 15)); 

      debugPrint("📱 Login response received: ${response.statusCode}");

      if (response.isSuccess) {

        stopLoader();

        navigationService.navigateTo(Routes.oTPPageRoute,
            argument: Routes.homeRoute);

        _performBackgroundTasks();
      } else {
        stopLoader();
        _handleLoginError(response);
      }
    } catch (e) {
      stopLoader();
      debugPrint("❌ Login failed: $e");
      _handleLoginException(e);
    }
  }

  void _performBackgroundTasks() {
    Future(() async {
      try {

        // Fetch user details (if needed)
        await userApiService.getUserDetails();

        // Initialize services that weren't critical for login
        await _initializeNonCriticalServices();

        debugPrint("✅ Background tasks completed");
      } catch (e) {
        debugPrint("⚠️ Background task failed (non-critical): $e");
        // Don't show error to user - they're already on OTP screen
      }
    });
  }

  Future<void> _initializeNonCriticalServices() async {
    try {
      if (!getIt<Initializer>().isCompleted) {
        await getIt<Initializer>().init();
      }
    } catch (e) {
    }
  }

  void _handleLoginError(ResModel response) {
    final message = response.message?.toLowerCase() ?? '';

    if (message.contains("verify") || message.contains("not found")) {
      showCustomToast("Please complete your phone verification first.");
      navigationService.navigateTo(Routes.oTPPageRoute,
          argument: 'registration');
    } else if (response.statusCode == 429) {
      showCustomToast("Too many requests. Please wait and try again.");
    } else {
      showCustomToast(response.message ?? "Login failed. Please try again.");
    }
  }

  void _handleLoginException(dynamic e) {
    if (e.toString().contains("TimeoutException")) {
      showCustomToast("Connection timeout. Please try again.");
    } else if (e.toString().contains("SocketException")) {
      showCustomToast("Network error. Please check your connection.");
    } else {
      showCustomToast("Something went wrong. Please try again.");
    }
  }

  Future<void> verifyPin(String enteredPin) async {
    try {
      final response = await auth.verifyPin(pin: enteredPin);

      if (response.isSuccess) {
        getIt<AppSessionManager>().setAuthenticated(true);
        navigationService.navigateToAndRemoveUntil(Routes.homeRoute);
      } else {
        setError(err: response.message ?? "Incorrect PIN");
      }
    } catch (e) {
      setError(err: "PIN verification failed");
    }
  }

  biometricAuth() async {
    FocusManager.instance.primaryFocus?.unfocus();
    startLoader();
    try {
      final biometricController = getIt<BiometricAuthController>();

      final success = await biometricController.authenticateWithBiometrics();

      if (success) {
        await getIt<UserApiService>().getUserDetails();
        saveAuthInfo();
        stopLoader();
        navigationService.navigateToReplace(Routes.homeRoute);
      } else {
        stopLoader();
        "Biometric authentication failed. Please try again.".toast();
      }
    } catch (e) {
      stopLoader();
      debugPrint('❌ Biometric auth error: $e');
      "Biometric authentication error. Please try again.".toast();
    }
  }

  saveAuthInfo() {
    final encryptionService = getIt<EncryptionService>();

    encryptionService.authInfo = OnDeviceAuthInfo(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
      fullName: userService.userCredentials.value.fullName,
    );
    encryptionService.saveAuthInfo(info: encryptionService.authInfo);
  }

  prefillDetails(LoginRequest? request) {
    if (request != null) {
      emailController.text = request.email ?? "";
      email = request.email ?? "";
      passwordController.text == request.password;
      password = request.password;
    }
  }

  Future<void> logout() async {
    try {
      startLoader();

      await authRepo.clearSession();

      userService.resetAllCredentials();
      userService.resetPasswordRetries();

      await storageService.deleteItem(key: currentUser);
      await storageService.deleteItem(key: refreshToken);

      await getIt<EncryptionService>().clearAuthInfo();
      await getIt<BioMetricsService>().clear();

      appCache.resetAllCachedData();

      getIt<AppSessionManager>().setAuthenticated(false);

      showCustomToast("Logged out successfully");
    } catch (e) {
      debugPrint("❌ Logout error: $e");
      showCustomToast("Logout failed. Please try again.");
    } finally {
      stopLoader();
      navigationService.navigateToAndRemoveUntil(Routes.phoneAuthPage);
    }
  }

  simulateLoading(String route) async {
    startLoader();
    await Future.delayed(const Duration(seconds: 4));
    stopLoader();
    if (hasOTP) {
      navigationService.navigateTo(route);
    }
  }

  registerPhoneNumber() async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res = await auth.registerPhoneNumber(phoneNo: phoneNo);
      if (res.isSuccess) {
        stopLoader();
        navigationService.navigateTo(Routes.oTPPageRoute,
            argument: Routes.notificationHandler);

        return;
      } else {
        stopLoader();
        showCustomToast(res.message!);
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  verifyOtp() async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res = await auth.verifyCode(code: phoneNo);
      if (res.isSuccess) {
        stopLoader();
        navigationService.navigateTo(Routes.oTPPageRoute,
            argument: Routes.notificationHandler);

        return;
      } else {
        stopLoader();
        showCustomToast(res.message!);
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  init() async {

    try {
      final timeout = const Duration(seconds: 5); 

      final future = getIt<UserApiService>().getUserDetails().timeout(timeout);

      future.then((res) {
        if (res.success ?? false) {
        } else {
          // Don't show error toast - user can still enter PIN
        }
      }).catchError((e) {
        debugPrint("User details error: $e");

        // ✅ Android 14: Log specific error types for debugging
        if (e.toString().contains("timeout")) {
          
        } else if (e.toString().contains("network")) {
          
        }
      });

      // ✅ Android 14: Add fallback timeout to prevent indefinite hanging
      Timer(timeout, () {
        debugPrint(
            " Fallback timeout reached - ensuring UI is responsive");
      });
    } catch (e) {
      debugPrint("❌ Init error: $e");
      // Don't block the UI
    }
  }

  sendOTP() async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res = await auth.login(
          phoneNo: userService.userCredentials.value.phoneNumber);

      if (res.isSuccess) {
        await getIt<UserApiService>().getUserDetails();
        stopLoader();

        return;
      } else {
        stopLoader();
        showCustomToast(res.message!);
      }
    } catch (e) {
      print(e.toString());
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  // Social Authentication Methods
  final SocialAuthService _socialAuthService = getIt<SocialAuthService>();

  Future<void> signInWithGoogle() async {
    try {
      startLoader();

      final socialData = await _socialAuthService.signInWithGoogle();

      if (socialData == null) {
        stopLoader();
        return; // User cancelled
      }


      final ResModel response = await auth.socialSignIn(
        thirdPartyUserId: socialData['firebaseToken'],
        provider: (socialData['provider'] as String).toUpperCase(),
        email: socialData['email'],
        profileImageUrl: socialData['photoURL'],
        phoneNumber: null, // Google doesn't provide phone number
      );

      stopLoader();

      if (response.isSuccess) {
        // Check if this is a new user or existing user
        final isNewUser = response.data['isNewUser'] ?? false;

        if (isNewUser) {
          // Navigate to profile completion
          navigationService.navigateTo(Routes.oTPPageRoute,
              argument: Routes.notificationHandler);
        } else {
          // Navigate to home
          navigationService.navigateToReplace(Routes.homeRoute);
        }
      } else {
        showCustomToast(response.message ?? "Google Sign-In failed");
      }
    } catch (e) {
      stopLoader();
      debugPrint("❌ Google Sign-In error: $e");
      showCustomToast("Google Sign-In failed. Please try again.");
    }
  }

  Future<void> signInWithApple() async {
    try {
      startLoader();

      final socialData = await _socialAuthService.signInWithApple();

      if (socialData == null) {
        stopLoader();
        return; // User cancelled
      }


      final ResModel response = await auth.socialSignIn(
        thirdPartyUserId: socialData['firebaseToken'],
        provider: (socialData['provider'] as String).toUpperCase(),
        email: socialData['email'],
        profileImageUrl: socialData['photoURL'],
        phoneNumber: null, // Apple doesn't provide phone number
      );

      stopLoader();

      if (response.isSuccess) {
        debugPrint("✅ Apple Sign-In successful");
        final isNewUser = response.data['isNewUser'] ?? false;

        if (isNewUser) {
          navigationService.navigateTo(Routes.oTPPageRoute,
              argument: Routes.notificationHandler);
        } else {
          navigationService.navigateToReplace(Routes.homeRoute);
        }
      } else {
        showCustomToast(response.message ?? "Apple Sign-In failed");
      }
    } catch (e) {
      stopLoader();
      debugPrint("❌ Apple Sign-In error: $e");
      showCustomToast("Apple Sign-In failed. Please try again.");
    }
  }
}
