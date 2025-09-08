import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mxe_mobile/constant/api-routes.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/user.service.dart';
import 'package:mxe_mobile/core/services/web-services/base-api.dart';
import 'package:mxe_mobile/utils/file-type-utils.dart';

class UploadApiService {
  final AuthenticationRepository authenticationRepository;
  UploadApiService(
      {required this.authenticationRepository,
      required this.userService,
      required this.cache});
  final UserService userService;
  final AppCache cache;

  Future<ResModel> uploadFile({required FormData data}) async {
    try {
      final token = await authenticationRepository.getUserToken();

      if (token == null || token.isEmpty) {
        throw Exception("Authentication token is missing..");
      }

      // Log upload details
      // debugPrint("Uploading file with token: $token");
      // debugPrint("Sending FormData to: ${ApiRoutes.uploadFiles}");

      final response = await connect().post(
        ApiRoutes.uploadFiles,
        data: data,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Accept": "application/json",
            "Content-Type": "multipart/form-data",
          },
          sendTimeout: const Duration(milliseconds: 30000),
          receiveTimeout: const Duration(milliseconds: 30000),
        ),
        onSendProgress: (sent, total) {
          final percent = (sent / total * 100).toStringAsFixed(1);
          debugPrint("Upload progress: $percent%");
        },
      );

      // debugPrint("Response status: ${response.statusCode}");
      // debugPrint("Response data type: ${response.data.runtimeType}");

      if (response.data == null) {
        throw Exception("Server returned null response");
      }

      // Case 1: Response is String (JSON string)
      if (response.data is String) {
        final jsonData = jsonDecode(response.data);
        return _parseResModel(jsonData, response.statusCode);
      }

      // Case 2: Response is already Map
      if (response.data is Map<String, dynamic>) {
        return _parseResModel(response.data, response.statusCode);
      }

      throw Exception("Unexpected response format");
    } on DioError catch (e) {
      return _handleDioError(e);
    } catch (e) {
      debugPrint("General Error: $e");
      return ResModel(
        message: "Unexpected error: ${e.toString()}",
        statusCode: 400,
        success: false,
      );
    }
  }

  ResModel _parseResModel(Map<String, dynamic> json, int? statusCode) {
    return ResModel(
      success: json['success'] ?? false,
      statusCode: json['code'] ?? statusCode ?? 200,
      message: json['message'] ?? 'Upload completed.',
      data: json['data'],
    );
  }

  ResModel _handleDioError(DioError e) {
    debugPrint("DioError: ${e.message}");
    if (e.response?.data is String &&
        e.response!.data.toString().contains('<!DOCTYPE html>')) {
      return ResModel(
        message: "Server returned an HTML error page.",
        statusCode: e.response?.statusCode ?? 503,
        success: false,
      );
    }

    try {
      if (e.response?.data != null) {
        if (e.response!.data is Map) {
          return resModelFromJson(e.response!.data);
        } else if (e.response!.data is String) {
          return resModelFromJson(jsonDecode(e.response!.data));
        }
      }
    } catch (_) {
      return ResModel(
        message: "Failed to decode error response",
        statusCode: 400,
        success: false,
      );
    }

    return ResModel(
      message: e.message,
      statusCode: e.response?.statusCode ?? 400,
      success: false,
    );
  }

}

Future<FormData> getFormData({required String filePath}) async {
  final file = File(filePath);

  // Check file exists before attempting to upload
  if (!await file.exists()) {
    throw Exception("File does not exist: $filePath");
  }

  // Get file mime type correctly
  final mimeType = getMimeType(file.path) ?? MediaType('application', 'octet-stream');

  // debugPrint("Creating FormData with file: ${file.path}");
  // debugPrint("File size: ${await file.length()} bytes");
  // debugPrint("MIME type: $mimeType");

  return FormData.fromMap({
    'files[]': await MultipartFile.fromFile(
      file.path,
      filename: file.path.split('/').last,
      contentType: mimeType,
    ),
  });
}
