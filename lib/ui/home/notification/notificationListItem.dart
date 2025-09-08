// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/constant/palette.dart';
// import 'package:mxe_mobile/core/model/notification-reponse.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/ui/home/notification/notification.vm.dart';
// import 'package:mxe_mobile/ui/home/notification/notification-bottomsheet.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:visibility_detector/visibility_detector.dart';

// class NotificationsListPage extends StatefulWidget {
//   List<NotificationModel> list;
//   String? title;
//   NotificationsViewModel? viewModel;

//   NotificationsListPage({
//     Key? key,
//     required this.list,
//     this.title,
//     this.viewModel,
//   }) : super(key: key);

//   @override
//   _NotificationsListPageState createState() => _NotificationsListPageState();
// }

// class _NotificationsListPageState extends State<NotificationsListPage> {
//   @override
//   void dispose() {
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return VisibilityDetector(
//       key: const Key('customers'),
//       onVisibilityChanged: (visibilityInfo) {
//         if (visibilityInfo.visibleFraction == 1) {}
//       },
//       child: Scaffold(
//           resizeToAvoidBottomInset: false,
//           backgroundColor: white,
//           body: widget.list.isEmpty
//               ? Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     54.sbH,
//                     Center(child: SvgPicture.asset('empty-icon'.svg)),
//                     48.sbH,
//                     AutoSizeText(
//                       "It's Empty here",
//                       style: GoogleFonts.plusJakartaSans(
//                           fontWeight: FontWeight.w700,
//                           fontSize: 16.sp,
//                           color: AppColors.bgContrast),
//                     )
//                   ],
//                 )
//               : SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       24.sbH,
//                       ...widget.list
//                           .map((e) {
//                             final type = getNotificationType(e.transactionType);
//                             return GestureDetector(
//                               behavior: HitTestBehavior.opaque,
//                               onTap: () => widget.title == 'requests'
//                                   ? showNotificationBottomSheet(context, e,
//                                       viewModel: widget
//                                           .viewModel // Pass the viewModel here
//                                       )
//                                   : null,
//                               child: Padding(
//                                 padding: const EdgeInsets.symmetric(
//                                     vertical: 20.0, horizontal: 20),
//                                 child: Row(
//                                   children: [
//                                     SvgPicture.asset("notification-topup".svg),
//                                     16.sbW,
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           AutoSizeText(
//                                             e.subject ?? "",
//                                             style: GoogleFonts.plusJakartaSans(
//                                                 fontSize: 16.sp,
//                                                 fontWeight: FontWeight.w400),
//                                           ),
//                                           10.sbH,
//                                           AutoSizeText(
//                                             e.message ?? "",
//                                             style: GoogleFonts.plusJakartaSans(
//                                                 fontSize: 14.sp,
//                                                 fontWeight: FontWeight.w400,
//                                                 color: AppColors.textLight),
//                                           )
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           })
//                           .toList()
//                           .toList()
//                     ],
//                   ),
//                 )),
//     );
//   }

//   NotificationsType getNotificationType(String? transactionType) {
//     switch (transactionType?.toLowerCase()) {
//       case 'fundrequest':
//         return NotificationsType.fundRequest;
//       case 'acceptrequest':
//         return NotificationsType.acceptRequest;
//       case 'declinerequest':
//         return NotificationsType.declineRequest;
//       case 'withdrawal':
//         return NotificationsType.withdrawal;
//       case 'transfer':
//         return NotificationsType.transfer;
//       case 'topup':
//         return NotificationsType.topUp;
//       default:
//         return NotificationsType.topUp;
//     }
//   }
// }

// // Rest of your enum stays the same...
// enum NotificationsType {
//   topUp(
//     title: "Wallet Top-up",
//     icon: "notification-topup",
//   ),
//   withdrawal(
//     title: "Withdrawal from USD Wallet",
//     icon: "notification-withdrawal",
//   ),
//   transfer(
//     title: "Transfer Successful",
//     icon: "notification-transfer",
//   ),
//   fundRequest(
//     title: "Fund Request",
//     icon: "notification-fund-request",
//     trailing: 'nt-funds-request',
//     color: Color(0xFFE6BF00),
//   ),
//   acceptRequest(
//     title: "Request Accepted",
//     icon: "notification-fund-accept",
//     trailing: 'nt-request-accept',
//     color: Color(0xFF30B651),
//   ),
//   declineRequest(
//     title: "Request Declined",
//     icon: "notification-fund-decline",
//     trailing: 'nt-request-decline',
//     color: Color(0xFFDB340B),
//   );

//   final String? title;
//   final String? icon;
//   final String? trailing;
//   final Color? color;
//   const NotificationsType({this.title, this.icon, this.trailing, this.color});
// }

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/constant/palette.dart';
import 'package:mxe_mobile/core/model/notification-reponse.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/ui/home/notification/notification.vm.dart';
import 'package:mxe_mobile/ui/home/notification/notification-bottomsheet.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:visibility_detector/visibility_detector.dart';

class NotificationsListPage extends StatefulWidget {
  List<NotificationModel> list;
  String? title;
  NotificationsViewModel? viewModel;

  NotificationsListPage({
    Key? key,
    required this.list,
    this.title,
    this.viewModel,
  }) : super(key: key);

  @override
  _NotificationsListPageState createState() => _NotificationsListPageState();
}

class _NotificationsListPageState extends State<NotificationsListPage> {
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: const Key('customers'),
      onVisibilityChanged: (visibilityInfo) {
        if (visibilityInfo.visibleFraction == 1) {}
      },
      child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: white,
          body: widget.list.isEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    54.sbH,
                    Center(child: SvgPicture.asset('empty-icon'.svg)),
                    48.sbH,
                    AutoSizeText(
                      "It's Empty here",
                      style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 16.sp,
                          color: AppColors.bgContrast),
                    )
                  ],
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      24.sbH,
                      ...widget.list
                          .map((e) {
                            final type = getNotificationType(e.transactionType);
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => widget.title == 'requests'
                                  ? showNotificationBottomSheet(context, e,
                                      viewModel: widget
                                          .viewModel // Pass the viewModel here
                                      )
                                  : null,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 20.0, horizontal: 20),
                                child: Row(
                                  children: [
                                    SvgPicture.asset("notification-topup".svg),
                                    16.sbW,
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AutoSizeText(
                                            e.subject ?? "",
                                            style: GoogleFonts.plusJakartaSans(
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w400),
                                          ),
                                          10.sbH,
                                          AutoSizeText(
                                            e.message ?? "",
                                            style: GoogleFonts.plusJakartaSans(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w400,
                                                color: AppColors.textLight),
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          })
                          .toList()
                          .toList()
                    ],
                  ),
                )),
    );
  }

  NotificationsType getNotificationType(String? transactionType) {
    switch (transactionType?.toLowerCase()) {
      case 'transaction':
        return NotificationsType.topUp; // Regular transactions
      case 'request':
        return NotificationsType.fundRequest; // Fund requests
      case 'acceptrequest':
        return NotificationsType.acceptRequest;
      case 'declinerequest':
        return NotificationsType.declineRequest;
      case 'withdrawal':
        return NotificationsType.withdrawal;
      case 'transfer':
        return NotificationsType.transfer;
      case 'topup':
        return NotificationsType.topUp;
      // Crypto cases (for when they're implemented)
      case 'crypto':
      case 'cryptodeposit':
      case 'crypto_deposit':
      case 'cryptotransaction':
        return NotificationsType.cryptoDeposit;
      case 'cryptowithdrawal':
      case 'crypto_withdrawal':
        return NotificationsType.cryptoWithdrawal;
      case 'cryptotransfer':
      case 'crypto_transfer':
        return NotificationsType.cryptoTransfer;
      default:
        // Debug: Print unknown types so you can see what's coming
        print("🔍 Unknown notification type: $transactionType");
        return NotificationsType.topUp;
    }
  }
}

enum NotificationsType {
  topUp(
    title: "Wallet Top-up",
    icon: "notification-topup",
  ),
  withdrawal(
    title: "Withdrawal from USD Wallet",
    icon: "notification-withdrawal",
  ),
  transfer(
    title: "Transfer Successful",
    icon: "notification-transfer",
  ),
  fundRequest(
    title: "Fund Request",
    icon: "notification-fund-request",
    trailing: 'nt-funds-request',
    color: Color(0xFFE6BF00),
  ),
  acceptRequest(
    title: "Request Accepted",
    icon: "notification-fund-accept",
    trailing: 'nt-request-accept',
    color: Color(0xFF30B651),
  ),
  declineRequest(
    title: "Request Declined",
    icon: "notification-fund-decline",
    trailing: 'nt-request-decline',
    color: Color(0xFFDB340B),
  ),
  // NEW: Crypto notification types
  cryptoDeposit(
    title: "Crypto Deposit",
    icon: "notification-topup", // You can change this icon
    color: Color(0xFF4CAF50),
  ),
  cryptoWithdrawal(
    title: "Crypto Withdrawal",
    icon: "notification-withdrawal",
    color: Color(0xFFFF9800),
  ),
  cryptoTransfer(
    title: "Crypto Transfer",
    icon: "notification-transfer",
    color: Color(0xFF2196F3),
  );

  final String? title;
  final String? icon;
  final String? trailing;
  final Color? color;
  const NotificationsType({this.title, this.icon, this.trailing, this.color});
}
