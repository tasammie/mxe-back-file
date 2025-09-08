import 'dart:convert';

import 'package:flutter/material.dart';

ResModel resModelFromJson(String str) => ResModel.fromJson(json.decode(str));
String resModelToJson(ResModel data) => json.encode(data.toJson());

String resModelDataToString(dynamic data) => json.encode(data);
dynamic resModelDataToJson(String data) => json.decode(data);

class ResModel {
  bool? success;
  String? message;
  dynamic data; // Can be Map<String, dynamic> or List<dynamic>
  bool? status;
  num? statusCode;
  UserD? userD;
  String? token;
  String? refreshToken;
  String? error;
  String? otp;
  bool? isSuccessful;
  String? responseCode;
  String? midenCardId;
  String? quidaxId;

  // bool get isSuccess =>
  //     (statusCode == 200 || statusCode == 201) &&
  //     (success == true || isSuccessful == true || responseCode == "000") &&
  //     data != null;

  bool get isSuccess =>
      (statusCode == 200 || statusCode == 201 || responseCode == "000") &&
          (success == true || isSuccessful == true) &&
          data != null ||
      (message?.toLowerCase().contains('successful') ?? false);

  ResModel({
    this.success = false,
    this.message,
    this.data,
    this.status,
    this.statusCode,
    this.token,
    this.refreshToken,
    this.userD,
    this.error,
    this.otp,
    this.isSuccessful = false,
    this.responseCode,
    this.midenCardId,
    this.quidaxId,
  });

  factory ResModel.fromJson(Map<String, dynamic> json) {
    dynamic data = json["data"] ?? {};

    if (data is String) {
      try {
        data = jsonDecode(data);
      } catch (e) {
        debugPrint("Failed to parse `data` as JSON: $e");
      }
    }

    // 🔹 Ensure that lists are properly handled
    // if (data is List) {
    //   data = List<Map<String, dynamic>>.from(data);
    // }

    if (data is List) {
      try {
        data = data
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      } catch (e) {
        debugPrint("⚠️ Failed to cast List items to Map<String, dynamic>: $e");
      }
    }

    // Debugging: Print the type and value of `data`
    // print('Data field type: ${data.runtimeType}');
    // print('Data field value: $data');

    return ResModel(
      success: json["success"],
      message: json["message"] ?? json["responseMessage"],
      data: data,
      statusCode: json['statusCode'] ?? json['code'],
      refreshToken: json['refreshToken'],
      token: json['token'],
      userD: json['userD'] == null
          ? json['user'] == null
              ? null
              : UserD.fromJson(json['user'])
          : UserD.fromJson(json['userD']),
      otp: json['otp'] == null ? null : json['otp'].toString(),
      isSuccessful: json['isSuccessful'] ?? (json["responseCode"] == "000"),
      responseCode: json['responseCode'],
      midenCardId: (data is Map) ? data["miden_card_id"] : null,
      error: json['error'],
      quidaxId: json["quidax_user_id"] ?? null,
    );
  }

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data,
        'statusCode': statusCode,
        "refreshToken": refreshToken ?? null,
        "token": token ?? null,
        "userD": userD ?? null,
        "otp": otp ?? null,
        "isSuccessful": isSuccessful,
        "responseCode": responseCode,
        "midenCardId": midenCardId,
        "error": error,
        "quidax_user_id": quidaxId,
      };

  @override
  String toString() {
    return 'ResModel{message: $message, data: $data, status: $status, statusCode: $statusCode, userD: ${userD.toString()}, token: $token, refreshToken: $refreshToken, error: $error, otp: $otp}';
  }

  ResModel copyWith({
    String? message,
    dynamic data,
    bool? status,
    String? error,
  }) =>
      ResModel(
        message: message ?? this.message,
        data: data ?? this.data,
        status: status ?? this.status,
        error: error ?? this.error,
      );
}

//
UserD userDFromJson(String str) => UserD.fromJson(json.decode(str));
String userDToJson(UserD data) => json.encode(data.toJson());

class UserD {
  String? id;
  String? username;
  String? firstname;
  String? lastname;
  String? othername;
  String? phonenumber;
  String? email;
  String? passwordharsh;
  String? userType;
  String? profilePicture;
  String? createdAt;
  String? updatedAt;

  UserD(
      {this.id,
      this.username,
      this.firstname,
      this.lastname,
      this.othername,
      this.phonenumber,
      this.email,
      this.passwordharsh,
      this.userType,
      this.profilePicture,
      this.createdAt,
      this.updatedAt});

  UserD.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    username = json['username'];
    firstname = json['firstname'];
    lastname = json['lastname'];
    othername = json['othername'];
    phonenumber = json['phonenumber'];
    email = json['email'];
    passwordharsh = json['passwordharsh'];
    userType = json['userType'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['username'] = username;
    data['firstname'] = firstname;
    data['lastname'] = lastname;
    data['othername'] = othername;
    data['phonenumber'] = phonenumber;
    data['email'] = email;
    data['passwordharsh'] = passwordharsh;
    data['userType'] = userType;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }

  @override
  String toString() {
    return 'UserD{id: $id, username: $username, firstname: $firstname, lastname: $lastname, othername: $othername, phonenumber: $phonenumber, email: $email, passwordharsh: $passwordharsh, userType: $userType, createdAt: $createdAt, updatedAt: $updatedAt}';
  }
}

class CustomerAccountModel {
  String? id;
  String? accountName;
  CustomerAccountModel({this.id, this.accountName});

  CustomerAccountModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? json["id"].toString();
    accountName = json["accountName"];
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "accountName": accountName,
      };
}

class BankResModel {
  bool? success;
  String? message;
  dynamic data;
  bool? status;
  num? statusCode;
  UserD? userD;
  String? token;
  String? refreshToken;
  String? error;
  String? otp;
  bool? isSuccessful;
  String? responseCode;
  String? midenCardId;

  bool get isSuccess =>
      (statusCode == 200 || statusCode == 201) &&
      (success == true || isSuccessful == true || responseCode == "000") &&
      data != null;

  BankResModel({
    this.success = false,
    this.message,
    this.data,
    this.status,
    this.statusCode,
    this.token,
    this.refreshToken,
    this.userD,
    this.error,
    this.otp,
    this.isSuccessful = false,
    this.responseCode,
    this.midenCardId,
  });

  factory BankResModel.fromJson(Map<String, dynamic> json) {
    dynamic data = json["data"];
    print('Data field type: ${data.runtimeType}');
    print('Data field value: $data');

    return BankResModel(
      success: json["success"],
      message: json["message"] ?? json["responseMessage"],
      data: data,
      statusCode: json['statusCode'] ?? json['code'],
      refreshToken: json['refreshToken'],
      token: json['token'],
      userD: json['userD'] == null
          ? json['user'] == null
              ? null
              : UserD.fromJson(json['user'])
          : UserD.fromJson(json['userD']),
      otp: json['otp'] == null ? null : json['otp'].toString(),
      isSuccessful: json['isSuccessful'] ?? (json["responseCode"] == "000"),
      responseCode: json['responseCode'],
      midenCardId: null, // Remove or handle differently
    );
  }

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data,
        'statusCode': statusCode,
        "refreshToken": refreshToken ?? null,
        "token": token ?? null,
        "userD": userD ?? null,
        "otp": otp ?? null,
        "isSuccessful": isSuccessful,
        "responseCode": responseCode,
        "midenCardId": midenCardId,
      };

  @override
  String toString() {
    return 'BankResModel{message: $message, data: $data, status: $status, statusCode: $statusCode, userD: ${userD.toString()}, token: $token, refreshToken: $refreshToken, error: $error, otp: $otp}';
  }

  BankResModel copyWith({
    String? message,
    dynamic data,
    bool? status,
    String? error,
  }) =>
      BankResModel(
        message: message ?? this.message,
        data: data ?? this.data,
        status: status ?? this.status,
        error: error ?? this.error,
      );
}

class TransactionResponse {
  final bool isSuccessful;
  final String responseMessage;
  final String responseCode;
  final List<Map<String, dynamic>> transactions;
  
  TransactionResponse({
    required this.isSuccessful,
    required this.responseMessage, 
    required this.responseCode,
    required this.transactions,
  });
  
  factory TransactionResponse.fromJson(Map<String, dynamic> json) {
    return TransactionResponse(
      isSuccessful: json['isSuccessful'] ?? false,
      responseMessage: json['responseMessage'] ?? '',
      responseCode: json['responseCode'] ?? '',
      transactions: json['transactions'] != null 
          ? List<Map<String, dynamic>>.from(json['transactions'])
          : [],
    );
  }
}
