class SchedulePaymentRequest {
  final String userId;
  final num amount;
  final bool runningStatus; 
  final String paymentType;
  final String duration; 
  final String provider;
  final String deviceNumber;
  final String deviceType;
  final String phoneNumber;
  final String product_id;

  SchedulePaymentRequest({
    required this.userId,
    required this.amount,
    required this.runningStatus, 
    required this.paymentType,
    required this.duration, 
    required this.provider,
    required this.deviceNumber,
    required this.deviceType,
    required this.phoneNumber,
    required this.product_id,
  });

  Map<String, dynamic> toJson() {
    return {
      "userId": userId,
      "amount": amount,
      "runningStatus": runningStatus, 
      "paymentType": paymentType,
      "duration": duration, 
     
      "provider": provider,
      "deviceNumber": deviceNumber,
      "deviceType": deviceType,
      "phoneNumber": phoneNumber,
      "product_id": product_id,
    };
  }

  factory SchedulePaymentRequest.fromJson(Map<String, dynamic> json) {
    return SchedulePaymentRequest(
      userId: json['userId'] ?? '',
      amount: json['amount'] ?? 0.0,
      runningStatus: json['runningStatus'] ?? false, 
      paymentType: json['paymentType'] ?? '',
      duration: json['duration'] ?? '',
     
      provider: json['provider'] ?? '',
      deviceNumber: json['deviceNumber'] ?? '',
      deviceType: json['deviceType'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      product_id: json['product_id'] ?? '',
    );
  }
}
