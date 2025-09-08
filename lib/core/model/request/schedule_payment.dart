
import 'package:intl/intl.dart';

class ScheduledPayment {
  final String id;
  final String paymentType;
  final String provider;
  final String deviceNumber;
  final num amount;
  final String duration;
  final bool runningStatus;
  final String? logoUrl;
  final bool? reminderEnabled;
  final DateTime? nextPaymentDate;

  ScheduledPayment({
    required this.id,
    required this.paymentType,
    required this.provider,
    required this.deviceNumber,
    required this.amount,
    required this.duration,
    required this.runningStatus,
    this.logoUrl,
    this.reminderEnabled,
    this.nextPaymentDate,
  });

  factory ScheduledPayment.fromJson(Map<String, dynamic> json) {
    return ScheduledPayment(
      id: json['_id']?.toString() ?? '', 
      paymentType:
          json['paymentType']?.toString() ?? 'Cable', 
      provider: json['provider']?.toString() ?? '', 
      deviceNumber:
          json['deviceNumber']?.toString() ?? '', 
      amount: num.tryParse(json['amount']?.toString() ?? '0') ??
          0, 
      duration: json['reminderFrequency']?.toString() ??
          'Every Month', 
      runningStatus: json['Runningsatus'] == true, 
      logoUrl: json['logoUrl']?.toString(), 
      reminderEnabled: json['reminderOn'] == true, 
      nextPaymentDate: json['nextPaymentDate'] != null
          ? DateTime.tryParse(json['nextPaymentDate'])
          : null,
    );
  }
}

class RecentPayment {
  final String serviceName;
  final DateTime paymentDate;
  final num amount;
  final String status;

  RecentPayment({
    required this.serviceName,
    required this.paymentDate,
    required this.amount,
    required this.status,
  });

  factory RecentPayment.fromJson(Map<String, dynamic> json) {
    return RecentPayment(
      serviceName: json['serviceName']?.toString() ?? '',
      paymentDate: DateTime.tryParse(json['paymentDate']?.toString() ?? '') ??
          DateTime.now(),
      amount: num.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? 'completed',
    );
  }

  String get formattedDate {
    return DateFormat('d MMMM - h:mm a').format(paymentDate);
  }

  String get formattedAmount {
    return 'NGN ${amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }
}
