// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/model/notification-reponse.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/core/styles/textstyles.dart';
// import 'package:mxe_mobile/ui/crypto/notifications/crypto-notifications.vm.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/appbar.dart';
// import 'package:mxe_mobile/widgets/empty-state.dart';
// import 'package:mxe_mobile/widgets/header-widget.dart';

// class CryptoNotifications extends StatefulWidget {
//   const CryptoNotifications({super.key});

//   @override
//   createState() => CryptoNotificationsState();
// }

// class CryptoNotificationsState extends State<CryptoNotifications> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgColor,
//       appBar: customAppBar("", bgColor: AppColors.bgColor),
//       body: BaseView<CryptoNotificationsViewModel>(
//         onModelReady: (model) =>
//             model.getCryptoNotifications(), // 🚀 Load real data
//         builder: (context, model, child) => RefreshIndicator(
//           onRefresh: model.refreshNotifications, // 🚀 Pull to refresh
//           child: Container(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               children: [
//                 header("Notifications"),
//                 16.sbH,

//                 // 🚀 Show real notifications or empty state
//                 Expanded(
//                   child: ValueListenableBuilder<List<NotificationModel>>(
//                     valueListenable: model.notifications,
//                     builder: (context, notifications, _) {
//                       if (notifications.isEmpty) {
//                         return const EmptyState(); // Show empty state if no crypto notifications
//                       }

//                       return ListView.builder(
//                         itemCount: notifications.length,
//                         itemBuilder: (context, index) {
//                           final notification = notifications[index];
//                           final formattedData =
//                               model.formatCryptoNotification(notification);

//                           return Container(
//                             margin: const EdgeInsets.symmetric(vertical: 8),
//                             padding: const EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               color: AppColors.white,
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(color: AppColors.border),
//                             ),
//                             child: Row(
//                               children: [
//                                 // 🚀 Crypto icon
//                                 Container(
//                                   width: 40,
//                                   height: 40,
//                                   decoration: BoxDecoration(
//                                     color:
//                                         AppColors.moderateBlue.withOpacity(0.1),
//                                     borderRadius: BorderRadius.circular(20),
//                                   ),
//                                   child: Icon(
//                                     _getCryptoIcon(
//                                         notification.transactionType),
//                                     color: AppColors.moderateBlue,
//                                     size: 20,
//                                   ),
//                                 ),
//                                 16.sbW,

//                                 // 🚀 Notification content
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         formattedData['title']!,
//                                         style: AppTextStyle.labelMdBold,
//                                         maxLines: 1,
//                                         overflow: TextOverflow.ellipsis,
//                                       ),
//                                       4.sbH,
//                                       Text(
//                                         formattedData['subtitle']!,
//                                         style: AppTextStyle.labelSmRegular
//                                             .copyWith(color: AppColors.grey),
//                                         maxLines: 2,
//                                         overflow: TextOverflow.ellipsis,
//                                       ),
//                                     ],
//                                   ),
//                                 ),

//                                 // 🚀 Date
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.end,
//                                   children: [
//                                     Text(
//                                       formattedData['date']!,
//                                       style: AppTextStyle.labelXsRegular
//                                           .copyWith(
//                                               color: AppColors.moderateBlue),
//                                     ),
//                                     if (formattedData['amount']!
//                                         .isNotEmpty) ...[
//                                       4.sbH,
//                                       Text(
//                                         formattedData['amount']!,
//                                         style: AppTextStyle.labelXsRegular
//                                             .copyWith(
//                                                 color: AppColors.textLight),
//                                       ),
//                                     ],
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           );
//                         },
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // 🚀 Get appropriate icon for crypto transaction type
//   IconData _getCryptoIcon(String? transactionType) {
//     final type = transactionType?.toLowerCase() ?? '';

//     if (type.contains('withdrawal') || type.contains('withdraw')) {
//       return Icons.arrow_upward;
//     } else if (type.contains('deposit') || type.contains('received')) {
//       return Icons.arrow_downward;
//     } else if (type.contains('swap') || type.contains('exchange')) {
//       return Icons.swap_horiz;
//     } else if (type.contains('trade') ||
//         type.contains('buy') ||
//         type.contains('sell')) {
//       return Icons.trending_up;
//     } else {
//       return Icons.currency_bitcoin;
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/ui/crypto/notifications/crypto-notifications.vm.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/empty-state.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';

class CryptoNotifications extends StatefulWidget {
  const CryptoNotifications({super.key});

  @override
  createState() => CryptoNotificationsState();
}

class CryptoNotificationsState extends State<CryptoNotifications> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: customAppBar("", bgColor: AppColors.bgColor),
      body: BaseView<CryptoNotificationsViewModel>(
        onModelReady: (model) => model.getCryptoNotifications(),
        builder: (context, model, child) => Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              header("Notifications"),
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: model.cryptoNotifications,
                  builder: (context, notifications, _) {
                    if (notifications.isEmpty) {
                      return const EmptyState();
                    }

                    return ListView.builder(
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final notification = notifications[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      notification.subject ??
                                          "Crypto Transaction",
                                      style: AppTextStyle.labelMdBold,
                                    ),
                                    8.sbH,
                                    Text(
                                      notification.message ?? "",
                                      style: AppTextStyle.labelSmRegular
                                          .copyWith(color: AppColors.grey),
                                    )
                                  ],
                                ),
                              ),
                              // Text(
                              //   formatDate(notification.createdAt),
                              //   style: AppTextStyle.labelXsRegular
                              //       .copyWith(color: AppColors.moderateBlue),
                              // )
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String formatDate(String? dateString) {
    if (dateString == null) return "";

    try {
      DateTime date = DateTime.parse(dateString);
      return "${date.day.toString().padLeft(2, '0')} "
          "${getMonthName(date.month)} "
          "${date.year.toString().substring(2)}";
    } catch (e) {
      return dateString;
    }
  }

  String getMonthName(int month) {
    const months = [
      "",
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];
    return months[month] ?? "";
  }
}
