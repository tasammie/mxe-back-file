
class SendMoneyRequest {
  String? bankName;
  String? userId;
  String? beneficiaryBankCode;
  String? beneficiaryAccountNumber;
  String? transactionPin;
  num? amount;

  SendMoneyRequest({
    this.bankName,
    this.userId,
    this.beneficiaryBankCode,
    this.beneficiaryAccountNumber,
    this.transactionPin,
    this.amount,
  });

  factory SendMoneyRequest.fromJson(Map<String, dynamic> json) {
    return SendMoneyRequest(
      bankName: json['bankName'],
      userId: json['userId'],
      beneficiaryBankCode: json['beneficiaryBankCode'],
      beneficiaryAccountNumber: json['beneficiaryAccountNumber'],
      transactionPin: json['transactionPin'],
      amount: json['amount'],
    );
  }

  SendMoneyRequest copyWith({
    String? bankName,
    String? userId,
    String? beneficiaryBankCode,
    String? accountNumber,
    String? transactionPin,
    int? amount,
  }) {
    return SendMoneyRequest(
      bankName: bankName ?? this.bankName,
      userId: userId ?? this.userId,
      beneficiaryBankCode: beneficiaryBankCode ?? this.beneficiaryBankCode,
      beneficiaryAccountNumber:
          beneficiaryAccountNumber ?? this.beneficiaryAccountNumber,
      transactionPin: transactionPin ?? this.transactionPin,
      amount: amount ?? this.amount,
    );
  }

  // ✅ FIXED: Match the API's expected field names exactly
  Map<String, dynamic> toJson() {
    return {
      'userId': userId, // ✅ Correct
      'bankName': bankName, // ✅ Fixed: was 'BankName'
      'bankCode': beneficiaryBankCode, // ✅ Fixed: was 'beneficiaryBankCode'
      'accountNumber':
          beneficiaryAccountNumber, // ✅ Fixed: was 'beneficiaryAccountNumber'
      'transactionPin': transactionPin, // ✅ Correct
      'amount': amount, // ✅ Correct
     
    };
  }

  @override
  String toString() {
    return 'SendMoneyRequest{bankName: $bankName, userId: $userId, bankCode: $beneficiaryBankCode, accountNumber: $beneficiaryAccountNumber, transactionPin: $transactionPin, amount: $amount}';
  }
}
