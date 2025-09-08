import 'dart:convert';

CryptoResModel cryptoResModelFromJson(String str) => CryptoResModel.fromJson(json.decode(str));
String cryptoResModelToJson(CryptoResModel data) => json.encode(data.toJson());

class CryptoResModel {
  bool? success;
  String? message;
  dynamic data;
  int? statusCode;

  bool get isSuccess => statusCode == 200 || statusCode == 201;

  CryptoResModel({this.success, this.message, this.data, this.statusCode});

  factory CryptoResModel.fromJson(Map<String, dynamic> json) => CryptoResModel(
        success: json["success"] ?? false,
        message: json["message"],
        data: json["data"],
        statusCode: json["code"] ?? json["statusCode"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data,
        "statusCode": statusCode,
      };

  @override
  String toString() {
    return 'CryptoResModel{success: $success, message: $message, data: $data, statusCode: $statusCode}';
  }
}
