// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/model/res_model.dart';
// import 'package:mxe_mobile/core/services/auth-repository.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/core/services/web-services/auth.api.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/auth/signup/singup-details.ui.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class OtpVerificationViewModel extends BaseViewModel {
//   bool error = false;
//   String? errorMessage_ = "";
//   String? otp;

//   setOtp(String v) {
//     otp = v;
//     notifyListeners();
//   }

//   setError({String? err}) {
//     error = true;
//     errorMessage_ =
//         err ?? "Incorrect Code. Please check the code and try again";
//     notifyListeners();
//   }

//   reverseError() {
//     error = false;
//     pinController.clear();
//     notifyListeners();
//   }

//   bool get hasOTP => otp.isNotNullNorEmpty && otp!.trim().length > 3;

//   final auth = getIt<AuthenticationApiService>();
//   final authRepo = getIt<AuthenticationRepository>();
//   TextEditingController emailController = TextEditingController();
//   TextEditingController passwordController = TextEditingController();
//   TextEditingController pinController = TextEditingController();

//   verifyOtp(String? route) async {
//     dropKeyboard();
//     startLoader();

//     try {
//       debugPrint("🔐 Starting OTP verification with code: $otp");
//       ResModel res = await auth.verifyCode(code: otp);

//       if (res.isSuccess) {
//         debugPrint("✅ OTP verification successful");
//         stopLoader();

//         navigationService.navigateTo(
//           route ?? Routes.notificationHandler,
//           argument: Routes.signupDetailsRoute, // Direct to signup details
//         );
//         return;
//       } else {
//         debugPrint("❌ OTP verification failed: ${res.message}");
//         stopLoader();
//         setError(err: res.message);
//         showCustomToast(res.message ?? "OTP verification failed");
//       }
//     } catch (e) {
//       debugPrint("❌ OTP verification exception: $e");
//       stopLoader();
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   resendOtp() async {
//     dropKeyboard();
//     startLoader();
//     try {
//       // print('resendong otp1:::::::::::');

//       await auth.resendCode();
//       stopLoader();
//       showCustomToast("OTP resent successfully.");
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       showCustomToast("Failed to resend OTP.");
//     }
//   }
// }


import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/core/services/web-services/auth.api.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/auth/signup/singup-details.ui.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class OtpVerificationViewModel extends BaseViewModel {
  bool error = false;
  String? errorMessage_ = "";
  String? otp;

  setOtp(String v) {
    otp = v;
    notifyListeners();
  }

  setError({String? err}) {
    error = true;
    errorMessage_ =
        err ?? "Incorrect Code. Please check the code and try again";
    notifyListeners();
  }

  reverseError() {
    error = false;
    pinController.clear();
    notifyListeners();
  }

  bool get hasOTP => otp.isNotNullNorEmpty && otp!.trim().length > 3;

  final auth = getIt<AuthenticationApiService>();
  final authRepo = getIt<AuthenticationRepository>();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController pinController = TextEditingController();

  // verifyOtp(String? route) async {
  //   dropKeyboard();
  //   startLoader();

  //   try {
  //     debugPrint("🔐 Starting OTP verification with code: $otp");
  //     ResModel res = await auth.verifyCode(code: otp);

  //     if (res.isSuccess) {
  //       debugPrint("✅ OTP verification successful");
  //       stopLoader();

  //       navigationService.navigateTo(
  //         route ?? Routes.notificationHandler,
  //         argument: Routes.signupDetailsRoute, // Direct to signup details
  //       );
  //       return;
  //     } else {
  //       debugPrint("❌ OTP verification failed: ${res.message}");
  //       stopLoader();
  //       setError(err: res.message);
  //       showCustomToast(res.message ?? "OTP verification failed");
  //     }
  //   } catch (e) {
  //     debugPrint("❌ OTP verification exception: $e");
  //     stopLoader();
  //     showCustomToast(genericErrorMessage);
  //   }
  // }

  verifyOtp(String? route) async {
  dropKeyboard();
  startLoader();
  try {
    debugPrint("🔐 Starting OTP verification with code: $otp");
    ResModel res = await auth.verifyCode(code: otp);
    if (res.isSuccess) {
      debugPrint("✅ OTP verification successful");
      stopLoader();
      
      // Check if route is home - if so, clear the navigation stack
      if (route == Routes.homeRoute) {
        navigationService.navigateToReplace(Routes.homeRoute);
      } else {
        navigationService.navigateTo(
          route ?? Routes.notificationHandler,
          argument: Routes.signupDetailsRoute,
        );
      }
      return;
    } else {
      debugPrint("❌ OTP verification failed: ${res.message}");
      stopLoader();
      setError(err: res.message);
      showCustomToast(res.message ?? "OTP verification failed");
    }
  } catch (e) {
    debugPrint("❌ OTP verification exception: $e");
    stopLoader();
    showCustomToast(genericErrorMessage);
  }
}

  resendOtp() async {
    dropKeyboard();
    startLoader();
    try {
      // print('resendong otp1:::::::::::');

      await auth.resendCode();
      stopLoader();
      showCustomToast("OTP resent successfully.");
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      showCustomToast("Failed to resend OTP.");
    }
  }
}

