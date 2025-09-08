// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/core/services/web-services/upload-api.dart';
// import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class VerificationViewModel extends BaseViewModel {
//   final userApi = getIt<UserApiService>();
//   final uploadApi = getIt<UploadApiService>();
//   final storageService = getIt<StorageService>();

//   // Simple state for KYC screens that still need it
//   String _idType = '';
//   String _idNumber = '';
//   String _country = 'NG';
//   XFile? _capturedFaceImage;

//   // Getters for backward compatibility
//   String get idType => _idType;
//   String get idNumber => _idNumber;
//   String get country => _country;
//   XFile? get capturedFaceImage => _capturedFaceImage;

//   // Simple setters for KYC screens
//   void updateIdType(String value) {
//     _idType = value;
//     notifyListeners();
//   }

//   void updateIdNumber(String value) {
//     _idNumber = value;
//     notifyListeners();
//   }

//   void updateCapturedFaceImage(XFile? image) {
//     _capturedFaceImage = image;
//     notifyListeners();
//   }

//   // Main responsibility: handle verification submission
//   Future<void> uploadVerificationDetails({
//     required BuildContext context,
//     required String idType,
//     required String idNumber,
//     required String imagePath,
//     required String bvn,
//   }) async {
//     startLoader();

//     try {
//       // Upload image first
//       final formData = await getFormData(filePath: imagePath);
//       final uploadRes = await uploadApi.uploadFile(data: formData);

//       if (!(uploadRes.success ?? false)) {
//         showCustomToast(uploadRes.message ?? "Failed to upload ID image");
//         return;
//       }

//       // Extract image URL
//       String? idImageUrl;
//       final data = uploadRes.data;

//       if (data is List && data.isNotEmpty && data[0] is String) {
//         idImageUrl = data[0];
//       } else {
//         showCustomToast("Upload succeeded, but image URL format is incorrect.");
//         return;
//       }

//       // Update user with verification details
//       final res = await userApi.updateUser(user: {
//         "IdName": idType,
//         "IdNumber": idNumber,
//         "IdImageUrl": idImageUrl,
//         "bvn": bvn,
//       });

//       if ((res.statusCode == 200 || res.statusCode == 201) ||
//           (res.success ?? false)) {
//         Navigator.pushNamed(
//           context,
//           Routes.faceVerificationPageRoute,
//           arguments: idType,
//         );
//       } else {
//         showCustomToast(res.message ?? "Failed to update user");
//       }
//     } catch (e) {
//       showCustomToast("Something went wrong: $e");
//     } finally {
//       stopLoader();
//     }
//   }
// }

// CURRENT WORKING VIEW MODEL:::::::::::::::::

// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/core/services/web-services/upload-api.dart';
// import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class VerificationViewModel extends BaseViewModel {
//   final userApi = getIt<UserApiService>();
//   final uploadApi = getIt<UploadApiService>();
//   final storageService = getIt<StorageService>();

//   // Simple state for KYC screens that still need it
//   String _idType = '';
//   String _idNumber = '';
//   String _country = 'NG';
//   XFile? _capturedFaceImage;

//   // Getters for backward compatibility
//   String get idType => _idType;
//   String get idNumber => _idNumber;
//   String get country => _country;
//   XFile? get capturedFaceImage => _capturedFaceImage;

//   // Simple setters for KYC screens
//   void updateIdType(String value) {
//     _idType = value;
//     notifyListeners();
//   }

//   void updateIdNumber(String value) {
//     _idNumber = value;
//     notifyListeners();
//   }

//   void updateCapturedFaceImage(XFile? image) {
//     _capturedFaceImage = image;
//     notifyListeners();
//   }

//   // Main responsibility: handle verification submission
//   Future<void> uploadVerificationDetails({
//     required BuildContext context,
//     required String idType,
//     required String idNumber,
//     required String imagePath,
//     required String bvn,
//   }) async {
//     startLoader();

//     try {
//       // Upload image first
//       final formData = await getFormData(filePath: imagePath);
//       final uploadRes = await uploadApi.uploadFile(data: formData);

//       if (!(uploadRes.success ?? false)) {
//         showCustomToast(uploadRes.message ?? "Failed to upload ID image");
//         return;
//       }

//       // Extract image URL
//       String? idImageUrl;
//       final data = uploadRes.data;

//       if (data is List && data.isNotEmpty && data[0] is String) {
//         idImageUrl = data[0];
//       } else {
//         showCustomToast("Upload succeeded, but image URL format is incorrect.");
//         return;
//       }

//       // Update user with verification details
//       final res = await userApi.updateUser(user: {
//         "IdName": idType,
//         "IdNumber": idNumber,
//         "IdImageUrl": idImageUrl,
//         "bvn": bvn,
//       });

//       if ((res.statusCode == 200 || res.statusCode == 201) ||
//           (res.success ?? false)) {
//         Navigator.pushNamed(
//           context,
//           Routes.faceVerificationPageRoute,
//           arguments: idType,
//         );
//       } else {
//         showCustomToast(res.message ?? "Failed to update user");
//       }
//     } catch (e) {
//       showCustomToast("Something went wrong: $e");
//     } finally {
//       stopLoader();
//     }
//   }
// }

// NEW TEST FOR THE BVN VERIFICATION FLOW:::::::::::::::::::

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/core/services/web-services/upload-api.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class VerificationViewModel extends BaseViewModel {
  final userApi = getIt<UserApiService>();
  final uploadApi = getIt<UploadApiService>();
  final storageService = getIt<StorageService>();

  // Simple state for KYC screens that still need it
  String _idType = '';
  String _idNumber = '';
  String _country = 'NG';
  XFile? _capturedFaceImage;

  // Getters for backward compatibility
  String get idType => _idType;
  String get idNumber => _idNumber;
  String get country => _country;
  XFile? get capturedFaceImage => _capturedFaceImage;

  // Simple setters for KYC screens
  void updateIdType(String value) {
    _idType = value;
    notifyListeners();
  }

  void updateIdNumber(String value) {
    _idNumber = value;
    notifyListeners();
  }

  void updateCapturedFaceImage(XFile? image) {
    _capturedFaceImage = image;
    notifyListeners();
  }

  // Main responsibility: handle verification submission
  Future<void> uploadVerificationDetails({
    required BuildContext context,
    required String idType,
    required String idNumber,
    required String imagePath,
    required String bvn,
  }) async {
    startLoader();

    try {
      // Upload image first
      final formData = await getFormData(filePath: imagePath);
      final uploadRes = await uploadApi.uploadFile(data: formData);

      if (!(uploadRes.success ?? false)) {
        showCustomToast(uploadRes.message ?? "Failed to upload ID image");
        return;
      }

      // Extract image URL
      String? idImageUrl;
      final data = uploadRes.data;

      if (data is List && data.isNotEmpty && data[0] is String) {
        idImageUrl = data[0];
      } else {
        showCustomToast("Upload succeeded, but image URL format is incorrect.");
        return;
      }

      // Update user with verification details
      final res = await userApi.updateUser(user: {
        "IdName": idType,
        "IdNumber": idNumber,
        "IdImageUrl": idImageUrl,
        "bvn": bvn,
      });

      if ((res.statusCode == 200 || res.statusCode == 201) ||
          (res.success ?? false)) {
        Navigator.pushNamed(
          context,
          Routes.faceVerificationPageRoute,
          arguments: {
            'idType': idType,
            'idNumber': idNumber,
          },
        );
      } else {
        showCustomToast(res.message ?? "Failed to update user");
      }
    } catch (e) {
      showCustomToast("Something went wrong: $e");
    } finally {
      stopLoader();
    }
  }
}
