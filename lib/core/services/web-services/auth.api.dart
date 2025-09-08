import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mxe_mobile/constant/api-routes.dart';
import 'package:mxe_mobile/core/model/request/auth.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/utils/network_exception.dart';
import 'package:mxe_mobile/utils/result-model-isolate.dart';

import '../../../constant/constants.dart';
import '../../model/res_model.dart';
import '../storage-service.dart';
import '../user.service.dart';
import 'base-api.dart';

class AuthenticationApiService {
  final StorageService storageService;
  final AuthenticationRepository authenticationRepository;
  AuthenticationApiService(this.storageService, this.authenticationRepository);
  UserService userService = getIt<UserService>();
  UserApiService userApiService = getIt<UserApiService>();

  Future registerPhoneNumber({required String? phoneNo}) async {
    try {
      Response response = await connect()
          .post(ApiRoutes.registerPhoneNumber, data: {'phoneNumber': phoneNo});
      // debugPrint("📨 registerPhoneNumber response: ${response.data}");
      // await storeToken(response);
      // authenticationRepository.saveIdAndToken(resModelFromJson(response.data).data as Map<String, dynamic>);
       final parser = ResModelParser(response.data);
       final res = await parser.parseInBackground();
    if (res.isSuccess && res.data is Map<String, dynamic>) {
      await authenticationRepository.saveIdAndToken(res.data as Map<String, dynamic>);
    }
      return res;
    } on DioError catch (e) {
      final parser = ResModelParser(e.response?.data ?? getErrorFromDio(e));
      return await parser.parseInBackground();
    } catch (e) {
      print(e.toString());
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future verifyCode({required String? code}) async {
    String? userId = await storageService.readItem(key: userID);
    debugPrint("🔐 Verifying OTP with userId: $userId");

    if (userId == null) {
      debugPrint("❌ No userId found - user must login first");
      return ResModel(message: "Please login first", statusCode: 400);
    }

    Vcode vcode = Vcode(uId: userId, verificationCode: code!);

    try {
      Response response =
          await connect().post(ApiRoutes.verifyCode, data: vcode.toMap());
      debugPrint('🎯 OTP Verification response: ${response.data}');

      ResModel res = resModelFromJson(response.data);

      if (res.isSuccess) {
        debugPrint("✅ OTP verification successful - checking for token");

        // Parse the response JSON to extract token
        final responseJson = response.data;
        String? extractedToken;

        // The token seems to be in the response but not in ResModel
        // Let's check the raw response
        if (responseJson is Map<String, dynamic>) {
          extractedToken = responseJson['token'] ??
              responseJson['authToken'] ??
              responseJson['access_token'] ??
              responseJson['data']?['token'] ??
              responseJson['data']?['authToken'];
        }

        if (extractedToken == null) {
          final responseString = response.data.toString();
          final tokenMatch =
              RegExp(r'"token":"([^"]+)"').firstMatch(responseString);
          if (tokenMatch != null) {
            extractedToken = tokenMatch.group(1);
            debugPrint(
                "✅ Extracted token from response string: ${extractedToken?.substring(0, 20)}...");
          }
        }

        // Create enriched data with the extracted token
        final responseData = res.data as Map<String, dynamic>;
        final enrichedData = {
          ...responseData,
          if (extractedToken != null) 'token': extractedToken,
          if (res.refreshToken != null) 'refreshToken': res.refreshToken,
        };

        await authenticationRepository.saveIdAndToken(enrichedData);

        // Verify token was saved
        final savedToken = await authenticationRepository.getUserToken();
        if (savedToken != null) {
          debugPrint("🎉 Token successfully saved and verified!");
        } else {
          debugPrint("⚠️ Token still not found after saving");
        }
      } else {
        debugPrint("❌ OTP verification failed: ${res.message}");
      }

      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      debugPrint("❌ OTP Verification DioError: ${e.response?.data}");
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      debugPrint("❌ OTP Verification Exception: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future resendCode() async {
    String? userId = await storageService.readItem(key: userID);
    try {
      // print('resendong otp2:::::::::::');

      Response response =
          await connect().get(ApiRoutes.resendOtpCode(userId ?? ""));
      // print('resendong otp3:::::::::::');

      debugPrint(response.data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      // print('resendong otp1error:::::::::::');

      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      // print('resendong otp1error:::::::::::');

      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future login({required String? phoneNo}) async {
    try {
      Response response = await connect()
          .post(ApiRoutes.loginRoute, data: {'phoneNumber': phoneNo});
      // debugPrint("📲 Attempting login with: $phoneNo");
      // debugPrint('🔑 Login response: ${response.data}');
      // debugPrint('🔑 Login response: ${response}');

      ResModel res = resModelFromJson(response.data);

      if (res.isSuccess) {
        // During login, we only save the userId, no token expected yet
        debugPrint("✅ Login successful - saving user ID only");
        await authenticationRepository
            .saveIdOnly(res.data as Map<String, dynamic>);
      } else {
        debugPrint("❌ Login failed: ${res.message}");
      }

      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      debugPrint("❌ Login DioError: ${e.response?.data}");
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      debugPrint("❌ Login Exception: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future verifyPin({required String pin}) async {
    try {
      // Get userId from storage
      String? userId = await storageService.readItem(key: userID);

      if (userId == null) {
        return ResModel(message: "User not authenticated", statusCode: 401);
      }

      Response response = await connect().post(ApiRoutes.verificationPin,
          data: {'userId': userId, 'pin': pin});
      debugPrint('🔐 PIN Verification response: ${response.data}');

      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future requestForgotPinOtp({required String? phoneNo}) async {
    try {
      Response response = await connect()
          .get(ApiRoutes.requestForgotPasswordOTP(phoneNo ?? ""));
      debugPrint(response.data);
      // authenticationRepository.saveIdOnly(resModelFromJson(response.data).data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future verifyForgotPinOtp({required String? otp}) async {
    try {
      Response response =
          await connect().get(ApiRoutes.verifyForgotPasswordOTP(otp ?? ""));
      debugPrint(response.data);
      // authenticationRepository.saveIdOnly(resModelFromJson(response.data).data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

  Future loginWithMailAndPassword(
      {required String? password, required String? email}) async {
    try {
      Response response = await connect().post(ApiRoutes.savedLoginRoute,
          data: {'email': email, 'password': password});
      debugPrint(response.data);
      // await storeToken(response);
        ResModel res = resModelFromJson(response.data);
    if (res.isSuccess && res.data is Map<String, dynamic>) {
      await authenticationRepository.saveIdAndToken(res.data as Map<String, dynamic>);
    }
      userService.getLocalUser(user: resModelFromJson(response.data).data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }

// Future signup(SignUpRequest request) async {
//     try {
//       Response response =
//           await connect().post(ApiRoutes.signUpRoute, data: request.toMap());

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         await storeToken(response);
//       }
//       print(response.data);

//       final parser = ResModelParser(response.data);
//       return await parser.parseInBackground();
//       // return resModelFromJson(response.data);
//     } on DioError catch (e) {
//       return resModelFromJson(
//         e.response?.data ?? getErrorFromDio(e),
//       );
//     } catch (e) {
//       return ResModel(message: e.toString(), statusCode: 400);
//     }
//   }

  ///request for otp to be sent to users email
  Future requestEmailOTP({String? email}) async {
    try {
      Response response = await connect()
          .post(ApiRoutes.requestEmailOTP, data: {"email": email});
      print(response.data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString());
    }
  }

  ///verify the otp the user provides
  Future verifyEmailOTP({String? email, String? otp}) async {
    try {
      Response response = await connect()
          .post(ApiRoutes.verifyEmailOTP, data: {"email": email, "otp": otp});
      print(response.data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      print("error message: ${e.message}");
      print("error message: ${e.type.name}");
      print("error response: ${e.response?.data.toString()}");
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString());
    }
  }

  // Future<void> storeToken(Response response) async {
  //   ResModel res = resModelFromJson(response.data);
  //   if (res.success == false) {
  //     debugPrint("❌ Login/Signup failed, skipping token storage.");
  //     return;
  //   }

  //   String? refreshTokenValue = res.refreshToken;
  //   Map<String, dynamic> dataMap = res.data is Map<String, dynamic>
  //       ? res.data as Map<String, dynamic>
  //       : {};

  //   String? tokenValue =
  //       dataMap['token']; // CHANGED: Get from dataMap instead of res.token

  //   debugPrint("📦 DataMap contents: $dataMap");

  //   if (tokenValue != null) {
  //     debugPrint("✅ Saving Token via AuthRepo: $tokenValue");
  //     await authenticationRepository.saveIdAndToken({
  //       ...dataMap,
  //       'token': tokenValue,
  //     });
  //   } else {
  //     debugPrint("⚠️ Token missing in response.");

  //     // FOR SIGNUP FLOW: Store userid even without token
  //     if (dataMap.containsKey('userid')) {
  //       debugPrint("💾 Storing userId for signup flow: ${dataMap['userid']}");
  //       await storageService.storeItem(key: 'userID', value: dataMap['userid']);
  //     }
  //   }

  //   if (refreshTokenValue != null) {
  //     await storageService.storeItem(
  //         key: refreshToken, value: refreshTokenValue);
  //   }
  // }

  Future requestForgotPasswordOTP({String? phone}) async {
    debugPrint("requestForgotPasswordOTP");
    try {
      Response response =
          await connect().get(ApiRoutes.requestForgotPasswordOTP(phone ?? ""));
      debugPrint(response.data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString());
    }
  }

  Future verifyForgotPasswordOTP({String? code}) async {
    debugPrint("verifyForgotPasswordOTP");
    try {
      Response response =
          await connect().get(ApiRoutes.verifyForgotPasswordOTP(code ?? ""));
      debugPrint(response.data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString());
    }
  }

  Future resetPassword({String? code, String? password}) async {
    debugPrint("resetPassword");
    try {
      Response response = await connect().post(ApiRoutes.resetPasswordRoute,
          data: {"uniqueVerificationCode": code, "newPassword": password});
      debugPrint(response.data);
      final parser = ResModelParser(response.data);
      return await parser.parseInBackground();
      // return resModelFromJson(response.data);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString());
    }
  }

  Future updateForgotPasswordOTP({UpdatePasswordRequest? request}) async {
    try {
      Response response = await connect()
          .post(ApiRoutes.updateForgotPassword, data: request?.toMap());
      if (response.statusCode == 200 || response.statusCode == 201) {
        return resModelFromJson(response.data).copyWith(status: true);
      }
      return resModelFromJson(response.data).copyWith(status: false);
    } on DioError catch (e) {
      return resModelFromJson(
        e.response?.data ?? getErrorFromDio(e),
      );
    } catch (e) {
      return ResModel(message: e.toString());
    }
  }

  Future<ResModel> socialSignIn({
    required String thirdPartyUserId,
    required String provider,
    String? email,
    String? profileImageUrl,
    String? phoneNumber,
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'thirdPartyUserId': thirdPartyUserId,
        'provider': provider,
        'email': email,
        'profileImageUrl': profileImageUrl,
        'phoneNumber': phoneNumber,
      };

      debugPrint("🌐 Social sign-in request: $requestBody");

      Response response = await connect().post(
        ApiRoutes.socialSignIn,
        data: requestBody,
      );

      debugPrint("📨 Social sign-in response: ${response.data}");

      // if (response.statusCode == 200 || response.statusCode == 201) {
      //   await storeToken(response);
      // }
       final parser = ResModelParser(response.data);
       final res = await parser.parseInBackground();
    if ((response.statusCode == 200 || response.statusCode == 201) && 
        res.isSuccess && res.data is Map<String, dynamic>) {
      await authenticationRepository.saveIdAndToken(res.data as Map<String, dynamic>);
    }

      return res;
    } on DioError catch (e) {
      debugPrint("❌ Social sign-in DioError: ${e.response?.data}");
      final parser = ResModelParser(e.response?.data ?? getErrorFromDio(e));
      return await parser.parseInBackground();
    } catch (e) {
      debugPrint("❌ Social sign-in Exception: $e");
      return ResModel(message: e.toString(), statusCode: 400);
    }
  }
}

class Vcode {
  final String uId;
  final String verificationCode;

  Vcode({required this.uId, required this.verificationCode});

  Map<String, dynamic> toMap() {
    return {
      'userId': uId,
      'uniqueVerificationCode': verificationCode,
    };
  }

  factory Vcode.fromMap(Map<String, dynamic> map) {
    return Vcode(
      uId: map['uId'] as String,
      verificationCode: map['verificationCode'] as String,
    );
  }
}
