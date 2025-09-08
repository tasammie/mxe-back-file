import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/biometrics-service.dart';
import 'package:mxe_mobile/core/services/encryption-service.dart';
import 'package:mxe_mobile/core/services/navigation_service.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/core/services/web-services/auth.api.dart';
import 'package:mxe_mobile/core/services/web-services/upload-api.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class ProfileViewModel extends BaseViewModel {
  ValueNotifier<bool> showBalance = ValueNotifier(false);

  final userApi = getIt<UserApiService>();
  final uploadApi = getIt<UploadApiService>();
  final navigationService = getIt<NavigationService>();
  final storageService = getIt<StorageService>();
  final auth = getIt<AuthenticationApiService>();
  final authRepo = getIt<AuthenticationRepository>(); // ✅ CORRECT!

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  ValueNotifier<File> imageFile = ValueNotifier(File(""));

  editProfileInitialization() {
    debugPrint("ProfileViewModel: initializing profile data");

    // Get current user data
    final currentUser = userService.userCredentials.value;

    // debugPrint("Current user first name: ${currentUser.firstName}");
    // debugPrint("Current user last name: ${currentUser.lastName}");

    // Initialize controllers with current values
    firstNameController.text = currentUser.firstName ?? "";
    lastNameController.text = currentUser.lastName ?? "";

    // debugPrint(
    //     "Controllers initialized - firstName: ${firstNameController.text}, lastName: ${lastNameController.text}");
  }

  init() {
    showBalance.value =
        userService.userCredentials.value.displayWalletBalance ?? false;
    notifyListeners();
  }

  updateUser() async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res = await userApi.updateUser(user: {
        "displayWalletBalance": showBalance.value,
      });
      if (res.success ?? false) {
        await userApi.getUserDetails();
        init();
        stopLoader();
        showCustomToast("Updated", success: true);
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

  Future<void> submitEditProfileChanges() async {
    dropKeyboard();
    startLoader();

    try {
      final firstName = firstNameController.text.trim();
      final lastName = lastNameController.text.trim();

      // debugPrint("Submitting profile changes:");
      // debugPrint("First Name: $firstName");
      // debugPrint("Last Name: $lastName");

      if (firstName.isEmpty || lastName.isEmpty) {
        showCustomToast("First and Last name cannot be empty");
        stopLoader();
        return;
      }

      // Check if there are any actual changes
      final currentFirstName =
          userService.userCredentials.value.firstName ?? "";
      final currentLastName = userService.userCredentials.value.lastName ?? "";

      if (firstName == currentFirstName && lastName == currentLastName) {
        // debugPrint("No changes detected in names, skipping API call");
        stopLoader();
        showCustomToast("No changes to update");
        return;
      }

      // debugPrint("Making API call to update profile");

      final res = await userApi.updateUser(user: {
        "firstName": firstName,
        "lastName": lastName,
      });

      // debugPrint("Update API response - success: ${res.success}");
      // debugPrint("Update API response - message: ${res.message}");

      if (res.isSuccess) {
        // Refresh user data
        // debugPrint("Profile updated, refreshing user details");
        await userApi.getUserDetails();

        stopLoader();
        showCustomToast("Profile updated successfully", success: true);

        // Navigate back to profile page
        navigationService.navigateTo(Routes.profilePageRoute);
      } else {
        stopLoader();
        showCustomToast(res.message ?? "Failed to update profile");
      }
    } catch (e) {
      // debugPrint("Error during profile update: $e");
      // debugPrint("Error type: ${e.runtimeType}");
      stopLoader();
      showCustomToast("Something went wrong. Please try again.");
    }
  }

  Future<void> uploadPhoto({required File file}) async {
    startLoader(); // Start loader for file upload

    try {
      // debugPrint("Attempting to upload photo: ${file.path}");

      if (!await file.exists()) {
        // debugPrint("File doesn't exist: ${file.path}");
        showCustomToast("Selected file doesn't exist");
        stopLoader();
        return;
      }

      // debugPrint("Creating form data for file upload");
      final formData = await getFormData(filePath: file.path);

      // Upload the file
      // debugPrint("Sending file upload request");
      final res = await uploadApi.uploadFile(data: formData);

      // Check if upload was successful
      if (res.success ?? false) {
        // debugPrint("File upload successful, response data: ${res.data}");

        final dataList = res.data;
        if (dataList is List && dataList.isNotEmpty) {
          final uploadedUrl = dataList.first;
          // debugPrint("Uploaded URL: $uploadedUrl");

          await updatePhoto(url: uploadedUrl);
          showCustomToast("Profile image updated successfully", success: true);
        } else {
          // debugPrint("Upload succeeded but no image URL returned");
          showCustomToast("Upload succeeded, but no image returned");
        }
      } else {
        // debugPrint("File upload failed: ${res.message}");
        showCustomToast(res.message ?? "Upload failed");
      }
    } catch (e) {
      // debugPrint("Upload error: $e");
      showCustomToast("Failed to upload image. Please try again.");
    } finally {
      stopLoader();
    }
  }

  Future<void> updatePhoto({required String url}) async {
    dropKeyboard();
    startLoader();

    try {
      // debugPrint("Updating profile image URL: $url");

      ResModel res = await userApi.updateUser(user: {
        "profileImageUrl": url,
      });

      if (res.success ?? false) {
        // debugPrint("Profile image updated successfully");
        await userApi.getUserDetails();
        init();
        stopLoader();
        showCustomToast("Updated Profile Image", success: true);
      } else {
        // debugPrint("Failed to update profile image: ${res.message}");
        stopLoader();
        showCustomToast(res.message!);
      }
    } catch (e) {
      debugPrint("Error updating profile image: $e");
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  Future<void> logout() async {
    try {
      startLoader();

      // 1. Reset user credentials and retry count
      userService.resetAllCredentials();
      userService.resetPasswordRetries();

      // 2. Clear authentication-specific storage (NOT all items)
      await authRepo.clearSession(); // Clears userID and token
      await getIt<EncryptionService>().clearAuthInfo();
      await getIt<BioMetricsService>().clear();

      // 3. Clear user-specific data only (preserve app settings)
      await storageService.deleteItem(key: currentUser);
      await storageService.deleteItem(key: token);
      await storageService.deleteItem(key: refreshToken);
      // DON'T clear onboarding flags, app settings, etc.
      appCache.resetAllCachedData();
      showCustomToast("Logged out successfully");
    } catch (e) {
      debugPrint("Logout error: $e");
      showCustomToast("Logout failed. Please try again.");
    } finally {
      stopLoader();
      navigationService.navigateToAndRemoveUntil(Routes.phoneAuthPage);
    }
  }

  // Future<void> deleteAccount() async {
  //   dropKeyboard();
  //   startLoader();

  //   try {
  //     ResModel res = await userApi.deleteUserAccount(
  //       phoneNumber: userService.userCredentials.value.phoneNumber,
  //     );
  //     if (res.success ?? false) {
  //       // Clear all user data and navigate to login
  //       await logout();
  //       navigationService.navigateToAndRemoveUntil(Routes.phoneAuthPage);
  //       showCustomToast("Account deleted successfully", success: true);
  //     } else {
  //       stopLoader();
  //       showCustomToast(res.message!);
  //     }
  //   } catch (e) {
  //     debugPrint("Error deleting account: $e");
  //     stopLoader();
  //     showCustomToast(genericErrorMessage);
  //   }
  // }
}
