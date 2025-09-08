import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/model/request/auth.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/model/user-model.dart';
import 'package:mxe_mobile/core/services/firebase-social-service.dart';
import 'package:mxe_mobile/core/services/web-services/auth.api.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class SignupViewModel extends BaseViewModel {
  final authApi = getIt<AuthenticationApiService>();
  final userApi = getIt<UserApiService>();

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController pinController = TextEditingController();
  TextEditingController mxeUserNameController = TextEditingController();
  TextEditingController confirmPinController = TextEditingController();

  ValueNotifier<List<String>> mxeNames = ValueNotifier([]);

  bool error = false;
  String? errorMessage_ = "";

  num noOfAttempts = 5;

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  String? fName;
  String? lName;
  String? pin;
  String? confirmPin;
  String? mxeTag;

  String? _firstName;
  String? _lastName;
  String? _email;
  String? _phone;
  String? _password;
  String? _confirmPassword;

  bool get hasFName => fName.isNotNullNorEmpty;
  bool get hasLName => lName.isNotNullNorEmpty;
  bool get hasNames => hasFName && hasLName;
  bool get hasEmail => _email.hasValue;
  bool get hasPin => pin.isNotNullNorEmpty && (pin?.length ?? 0) >= 4;
  bool get hasConfirmPin => confirmPin.isNotNullNorEmpty;
  bool get isPinMatch => pin == confirmPin;
  bool get isValidPins => hasPin && hasConfirmPin && isPinMatch;
  bool get hasMxeTag => mxeTag.isNotNullNorEmpty;

  num pageIndex = 0;

  bool? _termsAndConditions = false;
  bool get termsAndConditions => _termsAndConditions!;
  set termsAndConditions(bool v) {
    _termsAndConditions = v;
    notifyListeners();
  }

  ///TODO: add a way to verify mxe tag before proceeding
  bool get isValidInputs =>
      hasFName && hasLName && hasEmail && isValidPins && hasMxeTag;

  SignUpRequest get request => SignUpRequest(
        email: _email!.trim(),
        password: _password!.trim(),
        lastName: _lastName,
        firstName: _firstName,
        phone: _phone,
      );

  setError({String? err}) {
    if (noOfAttempts != 1) {
      error = true;
      noOfAttempts = noOfAttempts - 1;
      errorMessage_ =
          err ?? "Incorrect PIN. You have $noOfAttempts attempts left";
      notifyListeners();
    } else {
      navigationService.navigateToReplace(Routes.lockPageRoute);
    }
  }

  reverseError() {
    error = false;
    pinController.clear();
    notifyListeners();
  }

  updateNameAndEmail() async {
    await updateUser(
        user: UserData(email: _email, firstName: fName, lastName: lName),
        goHome: false);
  }

  updatePassword() async {
    await getMxeUserNameSuggestions(goHome: false);
    await updateUserPassword(goHome: false);
  }

  updateMxeTag() async {
    await addMxeRag();
  }

  set firstName(String v) {
    _firstName = v;
    notifyListeners();
  }

  set lastName(String v) {
    _lastName = v;
    notifyListeners();
  }

  set email(String v) {
    _email = v;
    notifyListeners();
  }

  set phone(String v) {
    _phone = v;
    notifyListeners();
  }

  set password(String v) {
    _password = v;
    notifyListeners();
  }

  set confirmPassword(String v) {
    _confirmPassword = v;
    notifyListeners();
  }

  toggleObscurePassword() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  toggleObscureConfirmPassword() {
    obscureConfirmPassword = !obscureConfirmPassword;
    notifyListeners();
  }

  setFName(String v) {
    fName = v;
    notifyListeners();
  }

  setLName(String v) {
    lName = v;
    notifyListeners();
  }

  setEmail(String v) {
    email = v;
    notifyListeners();
  }

  setPin(String v) {
    pin = v;
    notifyListeners();
  }

  setConfirmPin(String v) {
    confirmPin = v;
    notifyListeners();
  }

  setMXETag(String v, {bool useController = false}) {
    if (useController) {
      mxeUserNameController.text = v;
    }
    mxeTag = v;
    notifyListeners();
  }

  goForward() {
    if (pageIndex != 4) {
      pageIndex = pageIndex + 1;
      notifyListeners();
    }
  }

  goBack() {
    if (pageIndex != 0) {
      pageIndex = pageIndex - 1;
      notifyListeners();
    }
  }

  showValidationMessage() {
    switch (pageIndex) {
      case 0:
        if (!hasFName) {
          "Please enter a valid first name".toast();
        } else if (!hasLName) {
          "Please enter a valid last name".toast();
        }
        break;
      case 1:
        if (!hasEmail) {
          "Please enter a valid email".toast();
        }
        break;
      case 2:
        if (!hasPin) {
          "Please enter a valid pin".toast();
        }
        break;
      case 3:
        if (!hasConfirmPin) {
          "Please enter a valid confirm pin".toast();
        } else if (!isPinMatch) {
          "Pin and Confirm Pin do not match".toast();
        }
        break;
      case 4:
        if (!hasMxeTag) {
          "Please enter a valid mxe tag".toast();
        }
        break;
      default:
        break;
    }
  }

  proceed() async {
    userService.signUpRequest = request;
    navigationService.navigateTo(Routes.emailVerificationRoute);
  }

  updateUser({UserData? user, bool goHome = false}) async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res = await userApi.updateUser(user: user?.toJson());
      if (res.isSuccess) {
        stopLoader();
        if (goHome) {
          navigationService.navigateToReplace(Routes.homeRoute);
          // navigationService.navigateTo(
          //   Routes.homeRoute,
          // );
        } else {
          goForward();
        }

        return;
      } else {
        stopLoader();
        setError(err: res.message);
        showCustomToast(res.message!);
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  updateUserPassword({bool goHome = false}) async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res = await userApi.addPasswordAfterSignUp(password: pin);
      if (res.isSuccess) {
        stopLoader();
        if (goHome) {
          navigationService.navigateToReplace(Routes.homeRoute);
          // navigationService.navigateTo(
          //   Routes.homeRoute,
          // );
        } else {
          goForward();
        }

        return;
      } else {
        stopLoader();
        setError(err: res.message);
        showCustomToast(res.message!);
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  getMxeUserNameSuggestions({bool goHome = false}) async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res = await userApi.getMXEUserNameSuggestions(name: fName);
      if (res.isSuccess) {
        stopLoader();
        mxeNames.value = res.data.cast<String>();
      } else {
        stopLoader();
        setError(err: res.message);
        showCustomToast(res.message!);
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  addMxeRag({bool goHome = false}) async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res = await userApi.addMxeTag(tag: mxeTag);
      if (res.isSuccess) {
        await getIt<UserApiService>().getUserDetails();
        stopLoader();
        // navigationService.navigateTo(Routes.homeRoute);
        navigationService.navigateToReplace(Routes.homeRoute);
        return;
      } else {
        stopLoader();
        setError(err: res.message);
        showCustomToast(res.message!);
      }
    } catch (e) {
      debugPrint(e.toString());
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

      final ResModel response = await authApi.socialSignIn(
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

      final ResModel response = await authApi.socialSignIn(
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
