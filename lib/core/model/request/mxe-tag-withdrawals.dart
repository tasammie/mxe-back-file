class MxeTagWithdrawalRequest {
  String? mxetag;
  String? userId;
  String? transactionPin;
  String? note;
  num? amount;

  MxeTagWithdrawalRequest({
    this.mxetag,
    this.userId,
    this.transactionPin,
    this.amount,
    this.note,
  });

  factory MxeTagWithdrawalRequest.fromJson(Map<String, dynamic> json) {
    return MxeTagWithdrawalRequest(
      mxetag: json['receiverMxetag'], // ✅ Updated to match API
      userId: json['senderId'], // ✅ Updated to match API
      transactionPin: json['transactionPin'],
      amount: json['amount'],
      note: json['note'],
    );
  }

  MxeTagWithdrawalRequest copyWith({
    String? mxetag,
    String? userId,
    String? transactionPin,
    num? amount, // ✅ Changed from int to num
    String? note,
  }) {
    return MxeTagWithdrawalRequest(
      mxetag: mxetag ?? this.mxetag,
      userId: userId ?? this.userId,
      transactionPin: transactionPin ?? this.transactionPin,
      amount: amount ?? this.amount,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'senderId': userId,
      'receiverMxetag': mxetag, 
      'transactionPin': transactionPin,
      'amount': amount,
      'note': note ?? 'Transfer via MXE', 
    };
  }

  @override
  String toString() {
    return 'MxeTagWithdrawalRequest{mxetag: $mxetag, userId: $userId, transactionPin: $transactionPin, amount: $amount, note: $note}';
  }
}
