import 'package:mxe_mobile/routes/routes.dart';

class AirtimeAndDataBeneficiary {
  String? userId;
  String? name;
  String? provider;
  String? phoneNumber;

  AirtimeAndDataBeneficiary({
    this.userId,
    this.name,
    this.provider,
    this.phoneNumber,
  });

  factory AirtimeAndDataBeneficiary.fromJson(Map<String, dynamic> json) {
    return AirtimeAndDataBeneficiary(
      userId: json['userId'],
      name: json['name'],
      provider: json['Provider'],
      phoneNumber: json['PhoneNumber'],
    );
  }
  // 0427457719

  AirtimeAndDataBeneficiary copyWith({
    String? userId,
    String? name,
    String? provider,
    String? phoneNumber,
  }) {
    return AirtimeAndDataBeneficiary(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      provider: provider ?? this.provider,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'Name': name,
      'Provider': provider,
      'PhoneNumber': phoneNumber,
    };
  }

  @override
  String toString() {
    return 'AirtimeAndDataBeneficiary{userId: $userId, name: $name, Provider: $provider, PhoneNumber: $phoneNumber}';
  }
}

class AirtimeRequest {
  String? providerId;
  num? amount;
  String? phoneNumber;
  String? transactionPin;
  String? userid;

  AirtimeRequest({
    this.providerId,
    this.amount,
    this.phoneNumber,
    this.transactionPin,
    this.userid,
  });

  factory AirtimeRequest.fromJson(Map<String, dynamic> json) {
    return AirtimeRequest(
      providerId: json['providerId'],
      amount: json['amount'],
      phoneNumber: json['phoneNumber'],
      transactionPin: json['transactionPin'],
      userid: json['userid'],
    );
  }

  AirtimeRequest copyWith({
    String? providerId,
    num? amount,
    String? phoneNumber,
    String? transactionPin,
    String? userid,
  }) {
    return AirtimeRequest(
      providerId: providerId ?? this.providerId,
      amount: amount ?? this.amount,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      transactionPin: transactionPin ?? this.transactionPin,
      userid: userid ?? this.userid,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'providerId': providerId,
      'amount': amount,
      'phoneNumber': phoneNumber,
      'transactionPin': transactionPin,
      'userid': userid,
    };
  }

  @override
  String toString() {
    return 'AirtimeRequest{providerId: $providerId, amount: $amount, phoneNumber: $phoneNumber, transactionPin: $transactionPin, userid: $userid}';
  }
}

class BillService {
  final String id;
  final String name;
  final String displayName;
  final String code;

  BillService({
    required this.id,
    required this.name,
    required this.displayName,
    required this.code,
  });

  factory BillService.fromJson(Map<String, dynamic> json) {
    return BillService(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      displayName: json['displayName'] ?? '',
      code: json['code'] ?? '',
    );
  }
}

// class BillService {
//   final String id;
//   final String name;
//   final String displayName;
//   final String code;

//   BillService({
//     required this.id,
//     required this.name,
//     required this.displayName,
//     required this.code,
//   });

//   factory BillService.fromJson(Map<String, dynamic> json) {
//     return BillService(
//       id: json['code'] ??
//           '', // Use 'code' as the id since API doesn't provide 'id'
//       name: json['name'] ?? '',
//       displayName: json['displayName'] ?? '',
//       code: json['code'] ?? '',
//     );
//   }
// }

class DataPlan {
  final int serviceId;
  final num
      servicePrice; // ✅ Changed from int to num to handle both int and double
  final String serviceName;
  final int? mobileOperatorId;
  final String? validityPeriod;
  final String? dataValue;

  DataPlan({
    required this.serviceId,
    required this.servicePrice,
    required this.serviceName,
    this.mobileOperatorId,
    this.validityPeriod,
    this.dataValue,
  });

  factory DataPlan.fromJson(Map<String, dynamic> json) {
    return DataPlan(
      serviceId: json['serviceId'] as int,
      servicePrice: json['servicePrice'] as num, // ✅ Cast as num instead of int
      serviceName: json['serviceName'] as String,
      mobileOperatorId: json['mobileOperatorId'] as int?,
      validityPeriod: json['validityPeriod'] as String?,
      dataValue: json['dataValue'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'servicePrice': servicePrice,
      'serviceName': serviceName,
      'mobileOperatorId': mobileOperatorId,
      'validityPeriod': validityPeriod,
      'dataValue': dataValue,
    };
  }

  @override
  String toString() {
    return 'DataPlan(serviceId: $serviceId, servicePrice: $servicePrice, serviceName: $serviceName)';
  }
}

class ServiceCategory {
  final String id;
  final String name;
  final String identifier;
  final String service;
  final String vendor;
  final bool isFixedAmount;
  final String description;
  final String logoUrl;

  ServiceCategory({
    required this.id,
    required this.name,
    required this.identifier,
    required this.service,
    required this.vendor,
    required this.isFixedAmount,
    required this.description,
    required this.logoUrl,
  });

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      identifier: json['identifier'] ?? '',
      service: json['service'] ?? '',
      vendor: json['vendor'] ?? '',
      isFixedAmount: json['isFixedAmount'] ?? false,
      description: json['description'] ?? '',
      logoUrl: json['logoUrl'] ?? '',
    );
  }
}

class ServiceProduct {
  final String id;
  final String name;
  final String description;
  final num amount;
  final String categoryId;

  ServiceProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.amount,
    required this.categoryId,
  });

  factory ServiceProduct.fromJson(Map<String, dynamic> json) {
    return ServiceProduct(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      amount: json['amount'] ?? 0,
      categoryId: json['categoryId'] ?? '',
    );
  }
}

// Updated DataPurchaseRequest model to match your API structure

class DataPurchaseRequest {
  final String providerId;
  final String phoneNumber;
  final int dataPlanId;
  final String transactionPin;
  final String userid;

  DataPurchaseRequest({
    required this.providerId,
    required this.phoneNumber,
    required this.dataPlanId,
    required this.transactionPin,
    required this.userid,
  });

  Map<String, dynamic> toJson() {
    return {
      'providerId': providerId,
      'phoneNumber': phoneNumber,
      'dataPlanId': dataPlanId,
      'transactionPin': transactionPin,
      'userid': userid,
    };
  }

  @override
  String toString() {
    return 'DataPurchaseRequest(providerId: $providerId, phoneNumber: $phoneNumber, dataPlanId: $dataPlanId, userid: $userid)';
  }
}

class CablePlan {
  final String code;
  final num price;
  final String name;
  final String? shortCode;

  CablePlan({
    required this.code,
    required this.price,
    required this.name,
    this.shortCode,
  });

  // Getter for backward compatibility with existing code
  String get serviceName => name;
  num get servicePrice => price;
  String get serviceId => code;

  factory CablePlan.fromJson(Map<String, dynamic> json) {
    return CablePlan(
      code: json['code'] as String,
      price: json['price'] as num,
      name: json['name'] as String,
      shortCode: json['shortCode'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'price': price,
      'name': name,
      'shortCode': shortCode,
    };
  }

  @override
  String toString() {
    return 'CablePlan(code: $code, price: $price, name: $name)';
  }
}

class CablePurchaseRequest {
  final String providerId;
  final String smartCardNumber;
  final String cablePlanId;
  final String transactionPin;
  final String userid;
  final num amount;

  CablePurchaseRequest({
    required this.providerId,
    required this.smartCardNumber,
    required this.cablePlanId,
    required this.transactionPin,
    required this.userid,
    required this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      'providerId': providerId,
      'smartCardNumber': smartCardNumber,
      'cablePlanId': cablePlanId,
      'transactionPin': transactionPin,
      'userid': userid,
      'amount': amount,
    };
  }

  @override
  String toString() {
    return 'CablePurchaseRequest(providerId: $providerId, smartCardNumber: $smartCardNumber, cablePlanId: $cablePlanId, userid: $userid, amount: $amount)';
  }
}

class ElectricityPurchaseRequest {
  final String providerId;
  final String meterNumber;
  final num amount;
  final String merchantPlan; // Added merchant plan
  final String transactionPin;
  final String userid;

  ElectricityPurchaseRequest({
    required this.providerId,
    required this.meterNumber,
    required this.amount,
    required this.merchantPlan, // Added merchant plan
    required this.transactionPin,
    required this.userid,
  });

  Map<String, dynamic> toJson() {
    return {
      'providerId': providerId,
      'meterNumber': meterNumber,
      'amount': amount,
      'merchantPlan': merchantPlan, // Added merchant plan
      'transactionPin': transactionPin,
      'userid': userid,
    };
  }

  @override
  String toString() {
    return 'ElectricityPurchaseRequest(providerId: $providerId, meterNumber: $meterNumber, amount: $amount, merchantPlan: $merchantPlan, userid: $userid)';
  }
}