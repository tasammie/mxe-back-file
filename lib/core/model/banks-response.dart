
class BankModel {
  final String? bankName;
  final String? bankCode;
  final String? sortCode;

  BankModel({this.bankName, this.bankCode, this.sortCode});

  factory BankModel.fromJson(Map<String, dynamic> json) {
    return BankModel(
      bankName: json['bankName'],
      bankCode: json['bankCode'],
      sortCode: json['sortCode'],
    );
  }

  @override
  String toString() {
    return 'BankModel(bankName: $bankName, bankCode: $bankCode, sortCode: $sortCode)';
  }
}



class BankAccountDetails {
  final BankModel bank;           // ✅ Use your existing BankModel
  final String accountNumber;
  final String accountName;

  BankAccountDetails({
    required this.bank,
    required this.accountNumber,
    required this.accountName,
  });

  // Display text for UI
  String get displayText => '${bank.bankName} ($accountNumber)';
  
  // Convert to API format
  Map<String, dynamic> toApiFormat() => {
    'accountName': accountName,
    'bankName': bank.bankName ?? '',
    'accountNumber': accountNumber,
    'beneficiaryBankCode': bank.bankCode ?? '',
  };

  // Create from AddAccountPage result
  factory BankAccountDetails.fromAddAccountResult(Map<String, dynamic> result) {
    return BankAccountDetails(
      bank: result['bank'] as BankModel,  // ✅ Direct BankModel usage
      accountNumber: result['accountNumber']?.toString() ?? '',
      accountName: result['accountName']?.toString() ?? '',
    );
  }
}
