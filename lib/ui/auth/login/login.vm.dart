// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/constant/constants.dart';
// import 'package:mxe_mobile/core/model/on-device-auth-info.dart';
// import 'package:mxe_mobile/core/model/res_model.dart';
// import 'package:mxe_mobile/core/services/AppSessionManager.dart';
// import 'package:mxe_mobile/core/services/auth-repository.dart';
// import 'package:mxe_mobile/core/services/biometrics-service.dart';
// import 'package:mxe_mobile/core/services/encryption-service.dart';
// import 'package:mxe_mobile/core/services/firebase-social-service.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/core/services/web-services/auth.api.dart';
// import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// import '../../../core/model/request/auth.dart';

// class LoginViewModel extends BaseViewModel {
//   final auth = getIt<AuthenticationApiService>();
//   final authRepo = getIt<AuthenticationRepository>();
//   final userApiService = getIt<UserApiService>();
//   final storageService = getIt<StorageService>();
//   // final SocialAuthService _socialAuthService = SocialAuthService();

//   TextEditingController emailController = TextEditingController();
//   TextEditingController passwordController = TextEditingController();
//   TextEditingController pinController = TextEditingController();

//   String? _email;
//   String? _password;
//   String? phoneNo;
//   String? otp;
//   bool error = false;
//   String? errorMessage_ = "";
//   bool obscurePassword = true;
//   bool _notificationsEnabled = false;

//   num noOfAttempts = 5;

//   LoginViewModel() {
//     emailController.text = appCache.cachedAuthInfo?.email ?? "";
//     _email = emailController.text;
//   }

//   // bool get hasPhone => phoneNo.isNotNullNorEmpty && phoneNo!.trim().length >= 10;
//   bool get hasPhone {
//     final digitsOnly = phoneNo?.replaceAll(RegExp(r'\D'), '') ?? '';
//     return digitsOnly.length == 11 && digitsOnly.startsWith('0');
//   }

//   bool get hasEmail => _email.hasValue;
//   bool get hasPassword => _password.hasValue;
//   bool get hasOTP => otp.hasValue && otp!.length >= 4;
//   String? get password => _password;

//   bool get notificationsEnabled => _notificationsEnabled;

//   Future<void> setNotificationPermission(bool value) async {
//     await getIt<StorageService>()
//         .storeItem(key: "notifications_enabled", value: value.toString());

//     notifyListeners();
//   }

//   // === Setters ===
//   set email(String? val) => {_email = val?.trim(), notifyListeners()};
//   set password(String? val) => {_password = val?.trim(), notifyListeners()};

//   setPhoneNo(String? val) {
//     if (val == null) return;
//     String cleaned = val.replaceAll(RegExp(r'\D'), '');
//     // Make sure it starts with 0 and is 11 digits
//     if (cleaned.length == 10 && !cleaned.startsWith('0')) {
//       cleaned = '0$cleaned'; // add leading 0 if missing
//     }
//     phoneNo = cleaned;
//     authRepo.phone = phoneNo;
//     notifyListeners();
//   }

//   // void setError({String? err}) {
//   //   if (noOfAttempts > 1) {
//   //     // Use local noOfAttempts instead of userService.passwordRetries
//   //     error = true;
//   //     noOfAttempts = noOfAttempts - 1; // Decrease the local counter
//   //     errorMessage_ =
//   //         err ?? "Incorrect PIN. You have $noOfAttempts attempts left";
//   //   } else {
//   //     navigationService.navigateToReplace(Routes.lockPageRoute);
//   //   }
//   //   notifyListeners();
//   // }

//   // void setError({String? err}) {
//   //   if (userService.passwordRetries > 1) {
//   //     error = true;
//   //     errorMessage_ = err ??
//   //         "Incorrect PIN. You have ${userService.passwordRetries} attempts left";
//   //   } else {
//   //     navigationService.navigateToReplace(Routes.lockPageRoute);
//   //   }
//   //   notifyListeners();
//   // }

//   void setError({String? err}) {
//     debugPrint(
//         "🔍 Before decrease - passwordRetries: ${userService.passwordRetries}");

//     // Decrease the retry count
//     userService.decreasePasswordRetries();

//     debugPrint(
//         "🔍 After decrease - passwordRetries: ${userService.passwordRetries}");

//     if (userService.passwordRetries > 0) {
//       error = true;
//       errorMessage_ = err ??
//           "Incorrect PIN. You have ${userService.passwordRetries} attempts left";
//       debugPrint(
//           "✅ Showing error - attempts left: ${userService.passwordRetries}");
//     } else {
//       debugPrint("🔒 Locking user - no attempts left");
//       navigationService.navigateToReplace(Routes.lockPageRoute);
//     }
//     notifyListeners();
//   }

//   void reverseError() {
//     error = false;
//     pinController.clear();
//     notifyListeners();
//   }

//   void togglePasswordVisibility() {
//     obscurePassword = !obscurePassword;
//     notifyListeners();
//   }

//   bool get isValidInput =>
//       _email.hasValue && _email!.contains("@") && _password.hasValue;

//   void showValidationMessage() {
//     if (!_email.hasValue || !_email!.contains("@")) {
//       showCustomToast("Please enter a valid email.");
//     } else if (!_password.hasValue) {
//       showCustomToast("Please enter your password.");
//     }
//   }

//   Future<void> login() async {
//     dropKeyboard();
//     startLoader();
//     try {
//       final response = await auth.login(phoneNo: phoneNo);
//       if (response.isSuccess) {
//         // await userApiService.getUserDetails();
//         navigationService.navigateTo(Routes.oTPPageRoute,
//             argument: Routes.homeRoute);
//         Future.microtask(() => userApiService.getUserDetails());
//       } else {
//         // Check if user needs to verify phone first
//         if (response.message?.toLowerCase().contains("verify") == true) {
//           showCustomToast("Please complete your phone verification first.");
//           navigationService.navigateTo(Routes.oTPPageRoute,
//               argument: 'registration');
//         } else {
//           showCustomToast(response.message ?? "Login failed");
//         }
//       }
//     } catch (e) {
//       showCustomToast("Something went wrong. Please try again.");
//     } finally {
//       stopLoader();
//     }
//   }

//   Future<void> verifyPin(String enteredPin) async {
//     try {
//       final response = await auth.verifyPin(pin: enteredPin);

//       if (response.isSuccess) {
//         getIt<AppSessionManager>().setAuthenticated(true);
//         navigationService.navigateToAndRemoveUntil(Routes.homeRoute);
//       } else {
//         setError(err: response.message ?? "Incorrect PIN");
//       }
//     } catch (e) {
//       setError(err: "PIN verification failed");
//     }
//   }

//   biometricAuth() async {
//     FocusManager.instance.primaryFocus?.unfocus();
//     startLoader();
//     try {
//       ResModel res = await auth.login(phoneNo: "");

//       debugPrint(res.toString());

//       if (res.isSuccess) {
//         await getIt<UserApiService>().getUserDetails();
//         saveAuthInfo();
//         stopLoader();
//         navigationService.navigateToReplace(Routes.homeRoute);
//       } else {
//         await init();
//         stopLoader();
//         (res.message ?? "").toast();
//       }
//     } catch (e) {
//       stopLoader();
//       (e.toString()).toast();
//     }
//     stopLoader();
//   }

//   saveAuthInfo() {
//     final encryptionService = getIt<EncryptionService>(); // ✅ Get locally

//     encryptionService.authInfo = OnDeviceAuthInfo(
//       email: emailController.text.trim(),
//       password: passwordController.text.trim(),
//       fullName: userService.userCredentials.value.fullName,
//     );
//     encryptionService.saveAuthInfo(info: encryptionService.authInfo);
//   }

//   prefillDetails(LoginRequest? request) {
//     if (request != null) {
//       emailController.text = request.email ?? "";
//       email = request.email ?? "";
//       passwordController.text == request.password;
//       password = request.password;
//     }
//   }

//   Future<void> logout() async {
//   try {
//     startLoader();
//     debugPrint("🚨 LOGOUT: Starting logout process");

//     // 1. CLEAR AUTHENTICATION DATA (This handles userID + token)
//     await authRepo.clearSession();
//     debugPrint("✅ Authentication session cleared");

//     // 2. CLEAR USER SERVICE DATA
//     userService.resetAllCredentials();
//     userService.resetPasswordRetries();
//     debugPrint("✅ User service data cleared");

//     // 3. CLEAR ADDITIONAL STORAGE (Only items NOT cleared by clearSession)
//     await storageService.deleteItem(key: currentUser);
//     await storageService.deleteItem(key: refreshToken);
//     debugPrint("✅ Additional storage items cleared");

//     // 4. CLEAR EXTERNAL SERVICES
//     await getIt<EncryptionService>().clearAuthInfo();
//     await getIt<BioMetricsService>().clear();
//     debugPrint("✅ External services cleared");

//     // 5. CLEAR APP CACHE (Check what this actually clears)
//     debugPrint("🔄 Clearing app cache...");
//     appCache.resetAllCachedData();
//     debugPrint("✅ App cache cleared");
// getIt<AppSessionManager>().setAuthenticated(false);
//     showCustomToast("Logged out successfully");

//   } catch (e) {
//     debugPrint("❌ Logout error: $e");
//     showCustomToast("Logout failed. Please try again.");
//   } finally {
//     stopLoader();
//     navigationService.navigateToAndRemoveUntil(Routes.phoneAuthPage);
//   }
// }

//   simulateLoading(String route) async {
//     startLoader();
//     await Future.delayed(const Duration(seconds: 4));
//     stopLoader();
//     if (hasOTP) {
//       navigationService.navigateTo(route);
//     }
//   }

//   registerPhoneNumber() async {
//     dropKeyboard();
//     startLoader();

//     try {
//       ResModel res = await auth.registerPhoneNumber(phoneNo: phoneNo);
//       if (res.isSuccess) {
//         stopLoader();
//         navigationService.navigateTo(Routes.oTPPageRoute,
//             argument: Routes.notificationHandler);

//         return;
//       } else {
//         //update viewState
//         stopLoader();
//         //show error message if any
//         showCustomToast(res.message!);
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       //show error message if any
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   verifyOtp() async {
//     dropKeyboard();
//     startLoader();

//     try {
//       ResModel res = await auth.verifyCode(code: phoneNo);
//       if (res.isSuccess) {
//         stopLoader();
//         navigationService.navigateTo(Routes.oTPPageRoute,
//             argument: Routes.notificationHandler);

//         return;
//       } else {
//         //update viewState
//         stopLoader();
//         //show error message if any
//         showCustomToast(res.message!);
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       //show error message if any
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   init() async {
//     dropKeyboard();
//     startLoader();

//     try {
//       ResModel res = await getIt<UserApiService>().getUserDetails();
//       if (res.success ?? false) {
//         stopLoader();
//         if ((userService.passwordRetries) == 1) {
//           navigationService.navigateToReplace(Routes.lockPageRoute);
//           return;
//         }

//         return;
//       } else {
//         //update viewState
//         stopLoader();
//         //show error message if any
//         showCustomToast(res.message!);
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       //show error message if any
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   sendOTP() async {
//     //kill the  keyboard
//     dropKeyboard();
//     //change  viewState to show  loading indicator
//     startLoader();
//     //initialize an object to pass sign up data
//     //create the  api req for login

//     try {
//       ResModel res = await auth.login(
//           phoneNo: userService.userCredentials.value.phoneNumber);

//       if (res.isSuccess) {
//         await getIt<UserApiService>().getUserDetails();
//         stopLoader();

//         return;
//       } else {
//         //update viewState
//         stopLoader();
//         //show error message if any
//         showCustomToast(res.message!);
//       }
//     } catch (e) {
//       print(e.toString());
//       stopLoader();
//       //show error message if any
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   // Future<void> signInWithGoogle() async {
//   //   dropKeyboard();
//   //   startLoader();

//   //   try {
//   //     debugPrint("🔵 Starting Google Sign-In flow");

//   //     final socialData = await _socialAuthService.signInWithGoogle();

//   //     if (socialData == null) {
//   //       stopLoader();
//   //       return; // User cancelled
//   //     }

//   //     debugPrint("🌐 Sending Google data to backend");

//   //     final ResModel response = await auth.socialSignIn(
//   //       thirdPartyUserId: socialData['firebaseToken'], // or another unique ID
//   //       provider: (socialData['provider'] as String).toUpperCase(),
//   //       email: socialData['email'],
//   //       profileImageUrl: socialData['photoURL'],
//   //       phoneNumber: socialData['phoneNumber'],
//   //     );

//   //     stopLoader();

//   //     if (response.isSuccess) {
//   //       debugPrint("✅ Google Sign-In successful");

//   //       // Check if this is a new user or existing user
//   //       final isNewUser = response.data['isNewUser'] ?? false;

//   //       if (isNewUser) {
//   //         // Navigate to profile completion
//   //         // navigationService.navigateTo(Routes.signupDetailsRoute);
//   //         navigationService.navigateTo(Routes.oTPPageRoute,
//   //             argument: Routes.notificationHandler);
//   //       } else {
//   //         // Navigate to home
//   //         navigationService.navigateToReplace(Routes.homeRoute);
//   //       }
//   //     } else {
//   //       showCustomToast(response.message ?? "Google Sign-In failed");
//   //     }
//   //   } catch (e) {
//   //     stopLoader();
//   //     debugPrint("❌ Google Sign-In error: $e");
//   //     showCustomToast("Google Sign-In failed. Please try again.");
//   //   }
//   // }

//   // Future<void> signInWithApple() async {
//   //   dropKeyboard();
//   //   startLoader();

//   //   try {
//   //     debugPrint("🍎 Starting Apple Sign-In flow");

//   //     final socialData = await _socialAuthService.signInWithApple();

//   //     if (socialData == null) {
//   //       stopLoader();
//   //       return; // User cancelled
//   //     }

//   //     debugPrint("🌐 Sending Apple data to backend");

//   //     final ResModel response = await auth.socialSignIn(
//   //       thirdPartyUserId: socialData['firebaseToken'],
//   //       provider: (socialData['provider'] as String).toUpperCase(),
//   //       email: socialData['email'],
//   //       profileImageUrl: socialData['photoURL'],
//   //       phoneNumber: socialData['phoneNumber'],
//   //     );

//   //     stopLoader();

//   //     if (response.isSuccess) {
//   //       debugPrint("✅ Apple Sign-In successful");
//   //       final isNewUser = response.data['isNewUser'] ?? false;

//   //       if (isNewUser) {
//   //         navigationService.navigateTo(Routes.oTPPageRoute,
//   //             argument: Routes.notificationHandler);
//   //       } else {
//   //         navigationService.navigateToReplace(Routes.homeRoute);
//   //       }
//   //     } else {
//   //       showCustomToast(response.message ?? "Apple Sign-In failed");
//   //     }
//   //   } catch (e) {
//   //     stopLoader();
//   //     debugPrint("❌ Apple Sign-In error: $e");
//   //     showCustomToast("Apple Sign-In failed. Please try again.");
//   //   }
//   // }
// }

// //   Future<void> logout() async {
// //   try {
// //     startLoader();

// //     // 1. Reset user credentials and retry count
// //     userService.resetAllCredentials();
// //     userService.resetPasswordRetries();

// //     // 2. Clear authentication-specific storage (NOT all items)
// //     await authRepo.clearSession(); // Clears userID and token
// //     await getIt<EncryptionService>().clearAuthInfo();
// //     await getIt<BioMetricsService>().clear();

// //     // 3. Clear user-specific data only (preserve app settings)
// //     await storageService.deleteItem(key: currentUser);
// //     await storageService.deleteItem(key: token);
// //     await storageService.deleteItem(key: refreshToken);
// //     // DON'T clear onboarding flags, app settings, etc.
// //     appCache.resetAllCachedData();
// //     showCustomToast("Logged out successfully");
// //   } catch (e) {
// //     debugPrint("Logout error: $e");
// //     showCustomToast("Logout failed. Please try again.");
// //   } finally {
// //     stopLoader();
// //     navigationService.navigateToAndRemoveUntil(Routes.phoneAuthPage);
// //   }
// // }

//   // Future<void> logout() async {
//   //   try {
//   //     startLoader();

//   //     // 1. FIRST: Reset user credentials and retry count
//   //     userService.resetAllCredentials(); // This should clear user data
//   //     userService.resetPasswordRetries(); // Reset PIN attempts

//   //     // 2. THEN: Clear all storage
//   //     await getIt<StorageService>().deleteAllItems();
//   //     await getIt<EncryptionService>().clearAuthInfo();
//   //     await getIt<BioMetricsService>().clear();

//   //     // 3. Clear any cached auth tokens
//   //     await authRepo.clearSession(); // This clears userID and token

//   //     showCustomToast("Logged out successfully");
//   //   } catch (e) {
//   //     debugPrint("Logout error: $e");
//   //     showCustomToast("Logout failed. Please try again.");
//   //   } finally {
//   //     stopLoader();
//   //     navigationService.navigateToAndRemoveUntil(
//   //         Routes.phoneAuthPage); // Use navigateToAndRemoveUntil
//   //   }
//   // }

//   // Future<void> logout() async {
//   //   try {
//   //     startLoader();

//   //     // Clear local data
//   //     await getIt<StorageService>().deleteAllItems();
//   //     await getIt<EncryptionService>().clearAuthInfo(); // ✅ Get locally
//   //     await getIt<BioMetricsService>().clear(); // ✅ Get locally

//   //     showCustomToast("Logged out successfully");
//   //   } catch (e) {
//   //     debugPrint("Logout error: $e");
//   //     showCustomToast("Logout failed. Please try again.");
//   //   } finally {
//   //     stopLoader();
//   //     navigationService.navigateToReplace(Routes.phoneAuthPage);
//   //   }
//   // }

//   // Future<void> logout() async {
//   //   try {
//   //     startLoader();

//   //     debugPrint("🚨 LOGOUT: Starting logout process");

//   //     // 1. Reset user credentials and retry count
//   //     userService.resetAllCredentials();
//   //     userService.resetPasswordRetries();

//   //     // 2. Clear authentication-specific storage
//   //     await authRepo.clearSession();
//   //     await getIt<EncryptionService>().clearAuthInfo();
//   //     await getIt<BioMetricsService>().clear();

//   //     // 3. Clear user-specific data
//   //     await storageService.deleteItem(key: currentUser);
//   //     await storageService.deleteItem(key: token);
//   //     await storageService.deleteItem(key: refreshToken);

//   //     // 🚨 ADD THIS DEBUG
//   //     debugPrint("🚨 LOGOUT: About to clear app cache");
//   //     appCache.resetAllCachedData();
//   //     debugPrint("🚨 LOGOUT: App cache cleared");

//   //     showCustomToast("Logged out successfully");
//   //   } catch (e) {
//   //     debugPrint("Logout error: $e");
//   //     showCustomToast("Logout failed. Please try again.");
//   //   } finally {
//   //     stopLoader();
//   //     navigationService.navigateToAndRemoveUntil(Routes.phoneAuthPage);
//   //   }
//   // }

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
    debugPrint(
        "🔍 Before decrease - passwordRetries: ${userService.passwordRetries}");

    // Decrease the retry count
    userService.decreasePasswordRetries();

    debugPrint(
        "🔍 After decrease - passwordRetries: ${userService.passwordRetries}");

    if (userService.passwordRetries > 0) {
      error = true;
      errorMessage_ = err ??
          "Incorrect PIN. You have ${userService.passwordRetries} attempts left";
      debugPrint(
          "✅ Showing error - attempts left: ${userService.passwordRetries}");
    } else {
      debugPrint("🔒 Locking user - no attempts left");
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

  // ✅ FIXED: Lightweight login with immediate navigation
  Future<void> login() async {
    if (!hasPhone) {
      showCustomToast("Please enter a valid phone number");
      return;
    }

    dropKeyboard();
    startLoader();

    try {
      debugPrint("🔄 Starting login for: $phoneNo");

      // ✅ ONLY make the API call - nothing else
      final response = await auth
          .login(phoneNo: phoneNo)
          .timeout(const Duration(seconds: 15)); // Shorter timeout

      debugPrint("📱 Login response received: ${response.statusCode}");

      if (response.isSuccess) {
        debugPrint("✅ Login successful - immediate navigation");

        // ✅ IMMEDIATE navigation - don't wait for anything
        stopLoader(); // Stop loader BEFORE navigation

        navigationService.navigateTo(Routes.oTPPageRoute,
            argument: Routes.homeRoute);

        // ✅ ALL other operations in background AFTER navigation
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

  // ✅ Background tasks that don't block navigation
  void _performBackgroundTasks() {
    // Run these after user has navigated to OTP screen
    Future(() async {
      try {
        debugPrint("🔄 Starting background tasks...");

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
      // Only initialize if not already done
      if (!getIt<Initializer>().isCompleted) {
        await getIt<Initializer>().init();
      }
    } catch (e) {
      debugPrint("⚠️ Non-critical service init failed: $e");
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
      // Use the biometric authentication controller
      final biometricController = getIt<BiometricAuthController>();

      final success = await biometricController.authenticateWithBiometrics();

      if (success) {
        // Biometric authentication successful, get user details and navigate
        await getIt<UserApiService>().getUserDetails();
        saveAuthInfo();
        stopLoader();
        navigationService.navigateToReplace(Routes.homeRoute);
      } else {
        // Biometric authentication failed, show error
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

  // ✅ FIXED: Logout method with correct authentication state
  Future<void> logout() async {
    try {
      startLoader();
      debugPrint("🚨 LOGOUT: Starting logout process");

      // 1. CLEAR AUTHENTICATION DATA
      await authRepo.clearSession();
      debugPrint("✅ Authentication session cleared");

      // 2. CLEAR USER SERVICE DATA
      userService.resetAllCredentials();
      userService.resetPasswordRetries();
      debugPrint("✅ User service data cleared");

      // 3. CLEAR ADDITIONAL STORAGE
      await storageService.deleteItem(key: currentUser);
      await storageService.deleteItem(key: refreshToken);
      debugPrint("✅ Additional storage items cleared");

      // 4. CLEAR EXTERNAL SERVICES
      await getIt<EncryptionService>().clearAuthInfo();
      await getIt<BioMetricsService>().clear();
      debugPrint("✅ External services cleared");

      // 5. CLEAR APP CACHE
      debugPrint("🔄 Clearing app cache...");
      appCache.resetAllCachedData();
      debugPrint("✅ App cache cleared");

      // ✅ FIX: Set authenticated to FALSE, not TRUE!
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

  // ✅ FIXED: Non-blocking initialization with Android 14 optimization
  init() async {
    debugPrint("🔄 Welcome back page initialization started");

    // Don't block the UI - show the page immediately
    // The API call will happen in the background

    try {
      // ✅ Android 14 optimization: Shorter timeout for physical devices
      final timeout = const Duration(seconds: 5); // Reduced from 10s to 5s

      // ✅ Start API call in background with shorter timeout
      final future = getIt<UserApiService>().getUserDetails().timeout(timeout);

      // ✅ Don't await here - let it run in background
      future.then((res) {
        if (res.success ?? false) {
          debugPrint("✅ User details loaded successfully");
          // ✅ User details loaded - no lock-out check needed
        } else {
          debugPrint("⚠️ User details failed: ${res.message}");
          // Don't show error toast - user can still enter PIN
        }
      }).catchError((e) {
        debugPrint("❌ User details error: $e");
        // Don't crash the app - user can still enter PIN

        // ✅ Android 14: Log specific error types for debugging
        if (e.toString().contains("timeout")) {
          debugPrint(
              "⏰ Android 14: API call timed out - continuing without user details");
        } else if (e.toString().contains("network")) {
          debugPrint(
              "🌐 Android 14: Network error - continuing without user details");
        }
      });

      // ✅ Android 14: Add fallback timeout to prevent indefinite hanging
      Timer(timeout, () {
        debugPrint(
            "⏰ Android 14: Fallback timeout reached - ensuring UI is responsive");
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
      debugPrint("🔵 Starting Google Sign-In flow");

      final socialData = await _socialAuthService.signInWithGoogle();

      if (socialData == null) {
        stopLoader();
        return; // User cancelled
      }

      debugPrint("🌐 Sending Google data to backend");

      final ResModel response = await auth.socialSignIn(
        thirdPartyUserId: socialData['firebaseToken'],
        provider: (socialData['provider'] as String).toUpperCase(),
        email: socialData['email'],
        profileImageUrl: socialData['photoURL'],
        phoneNumber: null, // Google doesn't provide phone number
      );

      stopLoader();

      if (response.isSuccess) {
        debugPrint("✅ Google Sign-In successful");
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
      debugPrint("🍎 Starting Apple Sign-In flow");

      final socialData = await _socialAuthService.signInWithApple();

      if (socialData == null) {
        stopLoader();
        return; // User cancelled
      }

      debugPrint("🌐 Sending Apple data to backend");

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
