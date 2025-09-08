class CardModel {
  String? sId;
  String? userId;
  String? nameOncard;
  String? cardNumber;
  String? cardColor;
  String? expirationDate;
  bool? freezeStatus;
  String? expiration;
  String? balance;
  double? availableBalance;
  String? currencyCode;
  String? cardType;
  String? status;
  bool? isPhysical;
  bool? isLodged;
  String? bank;
  int? issuedAmount;
  String? isBusy;
  String? cvv;

  String? get cardId => sId ?? userId;
  bool get isFrozen => status?.toLowerCase().contains('suspended') ?? false;

  CardModel({
    this.sId,
    this.userId,
    this.nameOncard,
    this.cardNumber,
    this.cardColor,
    this.expirationDate,
    this.freezeStatus,
    this.expiration,
    this.balance,
    this.availableBalance,
    this.currencyCode,
    this.cardType,
    this.status,
    this.isPhysical,
    this.isLodged,
    this.bank,
    this.issuedAmount,
    this.isBusy,
    this.cvv,
  });

  CardModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'] ?? json['gatewayMerchantGuid'];
    userId = json['userId'];
    nameOncard = "${json['nameLine1'] ?? ''} ${json['nameLine2'] ?? ''}".trim();
    cardNumber = json['cardNumber'];
    cardColor = json['cardColor'];
    expirationDate = json['expirationDate'];
    freezeStatus = json['freezeStatus'];
    expiration = json['expiration'];
    balance = json['balance']?.toString() ?? "0.0";
    availableBalance = json['availableBalance']?.toDouble();
    currencyCode = json['currencyCode'];
    cardType = json['cardType'];
    status = json['status'];
    isPhysical = json['isPhysical'];
    isLodged = json['isLodged'];
    bank = json['bank']?.toString();
    issuedAmount = json['issuedAmount'];
    isBusy = json['isBusy']?.toString();
    cvv = json['cvv']; 
    freezeStatus = status?.toLowerCase().contains('suspended') ?? false;
  }

  // ✅ Serialization
  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'userId': userId,
      'nameOncard': nameOncard,
      'cardNumber': cardNumber,
      'cardColor': cardColor,
      'expirationDate': expirationDate,
      'freezeStatus': freezeStatus,
      'expiration': expiration,
      'balance': balance,
      'availableBalance': availableBalance,
      'currencyCode': currencyCode,
      'cardType': cardType,
      'status': status,
      'isPhysical': isPhysical,
      'isLodged': isLodged,
      'bank': bank,
      'issuedAmount': issuedAmount,
      'isBusy': isBusy,
      'cvv': cvv,
    };
  }
}

// class CardModel {
//   String? sId;
//   String? userId;
//   String? nameOncard;
//   String? cardNumber;
//   String? cardColor;
//   String? expirationDate;
//   bool? freezeStatus;
//   String? expiration;
//   String? balance;
//   double? availableBalance;
//   String? currencyCode;
//   String? cardType;
//   String? status;
//   bool? isPhysical;
//   bool? isLodged;
//   String? bank;
//   int? issuedAmount;
//   String? isBusy;
//   String? cvv;

//   String? get cardId => sId ?? userId;
//   bool get isFrozen => status?.toLowerCase().contains('suspended') ?? false;

//   CardModel({
//     this.sId,
//     this.userId,
//     this.nameOncard,
//     this.cardNumber,
//     this.cardColor,
//     this.expirationDate,
//     this.freezeStatus,
//     this.expiration,
//     this.balance,
//     this.availableBalance,
//     this.currencyCode,
//     this.cardType,
//     this.status,
//     this.isPhysical,
//     this.isLodged,
//     this.bank,
//     this.issuedAmount,
//     this.isBusy,
//     this.cvv,
//   });

//   CardModel.fromJson(Map<String, dynamic> json) {
//     // sId = json['_id'] ?? json['_id'];
//     sId = json['_id'] ?? json['gatewayMerchantGuid'];
//     userId = json['userId'];
//     nameOncard = "${json['nameLine1'] ?? ''} ${json['nameLine2'] ?? ''}".trim();
//     cardNumber = json['cardNumber'];
//     cardColor = json['cardColor'];
//     expirationDate = json['expirationDate'];
//     freezeStatus = json['freezeStatus'];
//     expiration = json['expiration'];
//     balance = json['balance']?.toString() ?? "0.0";
//     availableBalance = json['availableBalance']?.toDouble();
//     currencyCode = json['currencyCode'];
//     cardType = json['cardType'];
//     status = json['status'];
//     isPhysical = json['isPhysical'];
//     isLodged = json['isLodged'];
//     bank = json['bank']?.toString();
//     issuedAmount = json['issuedAmount'];
//     isBusy = json['isBusy']?.toString();
//     cvv = json['cvv']; // ✅ Add cvv from JSON
//     freezeStatus = status?.toLowerCase().contains('suspended') ?? false;
//   }

//   // ✅ Serialization
//   Map<String, dynamic> toJson() {
//     return {
//       '_id': sId,
//       'userId': userId,
//       'nameOncard': nameOncard,
//       'cardNumber': cardNumber,
//       'cardColor': cardColor,
//       'expirationDate': expirationDate,
//       'freezeStatus': freezeStatus,
//       'expiration': expiration,
//       'balance': balance,
//       'availableBalance': availableBalance,
//       'currencyCode': currencyCode,
//       'cardType': cardType,
//       'status': status,
//       'isPhysical': isPhysical,
//       'isLodged': isLodged,
//       'bank': bank,
//       'issuedAmount': issuedAmount,
//       'isBusy': isBusy,
//       'cvv': cvv,
//     };
//   }
// }

// import 'package:flutter/material.dart';

// class CardModel {
//   String? sId;
//   String? userId;
//   String? nameOncard;
//   String? cardNumber;
//   String? cardColor;
//   String? expirationDate;
//   bool? freezeStatus;
//   String? expiration;
//   String? balance;
//   double? availableBalance;
//   String? currencyCode;
//   String? cardType;
//   String? status;
//   bool? isPhysical;
//   bool? isLodged;
//   String? bank;
//   int? issuedAmount;
//   String? isBusy;
//   String? cvv;

//   String? get cardId => sId ?? userId;
//   bool get isFrozen => status?.toLowerCase().contains('suspended') ?? false;

//   CardModel({
//     this.sId,
//     this.userId,
//     this.nameOncard,
//     this.cardNumber,
//     this.cardColor,
//     this.expirationDate,
//     this.freezeStatus,
//     this.expiration,
//     this.balance,
//     this.availableBalance,
//     this.currencyCode,
//     this.cardType,
//     this.status,
//     this.isPhysical,
//     this.isLodged,
//     this.bank,
//     this.issuedAmount,
//     this.isBusy,
//     this.cvv,
//   });

//   // 🚀 FIXED: Enhanced fromJson to handle your API response structure
//   CardModel.fromJson(Map<String, dynamic> json) {
//     debugPrint("🔄 CardModel.fromJson - Input: $json");
//     debugPrint("🔄 Input type: ${json.runtimeType}");

//     // Handle nested data structure - your API returns {data: {...}}
//     final data = json['data'] ?? json;
//     debugPrint("🔄 Working with data: $data");

//     // Handle ID mapping - your API uses different ID fields
//     sId = data['_id'] ??
//         data['cardId'] ??
//         data['gatewayMerchantGuid'] ??
//         data['id']?.toString();

//     userId = data['userId']?.toString();

//     // Handle cardholder name - multiple possible sources
//     if (data['nameOncard']?.isNotEmpty == true) {
//       nameOncard = data['nameOncard'];
//     } else if (data['nameLine1'] != null || data['nameLine2'] != null) {
//       nameOncard =
//           "${data['nameLine1'] ?? ''} ${data['nameLine2'] ?? ''}".trim();
//     } else {
//       // Try other possible name fields
//       nameOncard = data['cardholderName']?.toString();
//     }

//     // Handle card number - your API might provide firstSix/lastFour instead
//     if (data['cardNumber']?.isNotEmpty == true) {
//       cardNumber = data['cardNumber'];
//     } else if (data['firstSix'] != null && data['lastFour'] != null) {
//       // Build card number from parts: "531993****9025"
//       cardNumber = "${data['firstSix']}****${data['lastFour']}";
//     } else if (data['maskPan']?.isNotEmpty == true) {
//       cardNumber = data['maskPan'];
//     }

//     cardColor = data['cardColor']?.toString() ?? '#000000';
//     expirationDate = data['expirationDate']?.toString();
//     freezeStatus = data['freezeStatus'] ?? false;

//     // Handle expiration - multiple possible formats
//     expiration = data['expiration']?.toString();

//     // Handle balance - multiple possible sources
//     balance = data['balance']?.toString() ??
//         data['availableBalance']?.toString() ??
//         "0.0";

//     // Handle availableBalance with proper conversion
//     if (data['availableBalance'] != null) {
//       if (data['availableBalance'] is num) {
//         availableBalance = data['availableBalance'].toDouble();
//       } else if (data['availableBalance'] is String) {
//         availableBalance = double.tryParse(data['availableBalance']) ?? 0.0;
//       }
//     } else {
//       availableBalance = 0.0;
//     }

//     currencyCode = data['currencyCode']?.toString() ?? 'USD';
//     cardType = data['cardType']?.toString() ?? data['cardBrand']?.toString();
//     status = data['status']?.toString();
//     isPhysical = data['isPhysical'] ?? false;
//     isLodged = data['isLodged'] ?? false;
//     bank = data['bank']?.toString();

//     // Handle issuedAmount
//     if (data['issuedAmount'] != null) {
//       if (data['issuedAmount'] is int) {
//         issuedAmount = data['issuedAmount'];
//       } else {
//         issuedAmount = int.tryParse(data['issuedAmount'].toString());
//       }
//     }

//     isBusy = data['isBusy']?.toString();
//     cvv = data['cvv']?.toString();

//     // Set freeze status based on status
//     freezeStatus = status?.toLowerCase().contains('suspended') ?? false;

//     // 🔍 Debug logging to see what was mapped
//     debugPrint("✅ CardModel created:");
//     debugPrint("  - ID: $sId");
//     debugPrint("  - Card Number: $cardNumber");
//     debugPrint("  - Available Balance: $availableBalance");
//     debugPrint("  - Status: $status");
//     debugPrint("  - Expiration: $expiration");
//     debugPrint("  - Name on Card: $nameOncard");
//     debugPrint("  - Currency: $currencyCode");
//     debugPrint("  - Is Frozen: $isFrozen");
//   }

//   // ✅ Enhanced serialization
//   Map<String, dynamic> toJson() {
//     return {
//       '_id': sId,
//       'userId': userId,
//       'nameOncard': nameOncard,
//       'cardNumber': cardNumber,
//       'cardColor': cardColor,
//       'expirationDate': expirationDate,
//       'freezeStatus': freezeStatus,
//       'expiration': expiration,
//       'balance': balance,
//       'availableBalance': availableBalance,
//       'currencyCode': currencyCode,
//       'cardType': cardType,
//       'status': status,
//       'isPhysical': isPhysical,
//       'isLodged': isLodged,
//       'bank': bank,
//       'issuedAmount': issuedAmount,
//       'isBusy': isBusy,
//       'cvv': cvv,
//     };
//   }

//   @override
//   String toString() {
//     return 'CardModel{id: $sId, cardNumber: $cardNumber, balance: $availableBalance, status: $status}';
//   }
// }
