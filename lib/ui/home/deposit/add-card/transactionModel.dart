class TransactionModel {
  final String amount;
  final String dateTime;
  final String status;
  final String transactionType;
  final String referenceNumber;
  final String source;
  final String details;

  TransactionModel({
    required this.amount,
    required this.dateTime,
    required this.status,
    required this.transactionType,
    required this.referenceNumber,
    required this.source,
    required this.details,
  });
}
