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
