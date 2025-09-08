// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/model/notification-reponse.dart';
// import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class CryptoNotificationsViewModel extends BaseViewModel {
//   ValueNotifier<List<NotificationModel>> notifications = ValueNotifier([]);
//   final userApi = getIt<UserApiService>();

//   // Get crypto-related notifications
//   Future<void> getCryptoNotifications() async {
//     dropKeyboard();
//     startLoader();

//     try {
//       // Use the same endpoint as finance side
//       NotificationResponse response = await userApi.getNotifications();

//       if (response.success ?? false) {
//         stopLoader();

//         // Filter for crypto-related notifications
//         List<NotificationModel> cryptoNotifications =
//             _filterCryptoNotifications(response.data ?? []);
//         notifications.value = cryptoNotifications;

//         debugPrint(
//             "🚀 Crypto notifications filtered: ${cryptoNotifications.length} out of ${response.data?.length ?? 0}");
//       } else {
//         stopLoader();
//         showCustomToast("Failed to load notifications");
//       }
//     } catch (e) {
//       debugPrint("❌ Error loading crypto notifications: $e");
//       stopLoader();
//       showCustomToast("Error loading notifications");
//     }
//   }

//   // Filter notifications to show only crypto-related ones
//   List<NotificationModel> _filterCryptoNotifications(
//       List<NotificationModel> allNotifications) {
//     return allNotifications.where((notification) {
//       final type = notification.transactionType?.toLowerCase() ?? '';
//       final message = notification.message?.toLowerCase() ?? '';
//       final subject = notification.subject?.toLowerCase() ?? '';

//       // Crypto keywords: Look for crypto-related terms
//       final cryptoKeywords = [
//         // Transaction types
//         'withdrawal', 'withdraw', 'deposit', 'swap', 'trade', 'buy', 'sell',

//         // Crypto currencies
//         'btc', 'bitcoin', 'eth', 'ethereum', 'usdt', 'bnb', 'ada', 'sol', 'dot',
//         'crypto', 'cryptocurrency', 'coin', 'token',

//         // Crypto actions
//         'received', 'sent', 'transferred', 'exchanged', 'converted'
//       ];

//       // Check if notification contains any crypto keywords
//       return cryptoKeywords.any((keyword) =>
//           type.contains(keyword) ||
//           message.contains(keyword) ||
//           subject.contains(keyword));
//     }).toList();
//   }

//   // Format crypto notification for display
//   Map<String, String> formatCryptoNotification(NotificationModel notification) {
//     return {
//       'title': notification.subject ?? 'Crypto Transaction',
//       'subtitle': notification.message ?? 'Crypto activity',
//       'date': _formatDate(DateTime.tryParse(notification.creationDate ?? '')),
//       'amount': notification.amount?.toString() ?? '',
//     };
//   }

//   // Format date
//   String _formatDate(DateTime? date) {
//     if (date == null) return '';

//     final now = DateTime.now();
//     final difference = now.difference(date);

//     if (difference.inDays == 0) {
//       return 'Today';
//     } else if (difference.inDays == 1) {
//       return 'Yesterday';
//     } else if (difference.inDays < 7) {
//       return '${difference.inDays} days ago';
//     } else {
//       return '${date.day.toString().padLeft(2, '0')} ${_getMonthName(date.month)} ${date.year.toString().substring(2)}';
//     }
//   }

//   String _getMonthName(int month) {
//     const months = [
//       'Jan',
//       'Feb',
//       'Mar',
//       'Apr',
//       'May',
//       'Jun',
//       'Jul',
//       'Aug',
//       'Sep',
//       'Oct',
//       'Nov',
//       'Dec'
//     ];
//     return months[month - 1];
//   }

//   // Refresh notifications
//   Future<void> refreshNotifications() async {
//     await getCryptoNotifications();
//   }
// }
import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/model/notification-reponse.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class CryptoNotificationsViewModel extends BaseViewModel {
  ValueNotifier<List<NotificationModel>> cryptoNotifications =
      ValueNotifier([]);
  final userApi = getIt<UserApiService>();

  getCryptoNotifications() async {
    dropKeyboard();
    startLoader();

    try {
      NotificationResponse response = await userApi.getNotifications();

      if (response.success ?? false) {
        stopLoader();

        // Filter for crypto-only notifications
        List<NotificationModel> allNotifications = response.data ?? [];
        List<NotificationModel> cryptoOnly =
            allNotifications.where((notification) {
          return isCryptoType(notification.transactionType);
        }).toList();

        cryptoNotifications.value = cryptoOnly;
        debugPrint("🟡 Found ${cryptoOnly.length} crypto notifications");
      } else {
        stopLoader();
        showCustomToast("Failed to load crypto notifications");
      }
    } catch (e) {
      debugPrint("Error loading crypto notifications: $e");
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  bool isCryptoType(String? transactionType) {
    if (transactionType == null) return false;

    String type = transactionType.toLowerCase();

    // Debug: Print all transaction types to see what we're getting
    debugPrint("🔍 Transaction type: $transactionType");

    return type == 'crypto';
  }
}
