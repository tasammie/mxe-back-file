import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/model/notification-reponse.dart';
import 'package:mxe_mobile/ui/home/notification/notificationListItem.dart';
import 'package:mxe_mobile/ui/home/notification/notification.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';

class NotificationBottomSheet extends StatelessWidget {
  final NotificationModel type;
  final NotificationsViewModel? viewModel;

  NotificationBottomSheet({
    Key? key,
    required this.type,
    this.viewModel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      child: Container(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              24.sbH,
              SvgPicture.asset("topup".svg),
              8.sbH,
              Text(
                "${type.creationDate!.formatDateTime} ",
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w400, fontSize: 14.sp),
              ),
              8.0.sbH,
              24.0.sbH,
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Transaction Type',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      type.subject ?? "",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Status',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      type.status ?? "",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w400,
                        color: getColor(type.status!),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (type == NotificationsType.acceptRequest)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Reference Number',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            type.sId ?? "N/A",
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w400,
                              fontSize: 14,
                            ),
                          ),
                          4.sbW,
                          GestureDetector(
                              onTap: () => copyToClipBoard(type.sId ?? ""),
                              behavior: HitTestBehavior.opaque,
                              child: SvgPicture.asset('copy-small'.svg))
                        ],
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Amount ',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      formatPrice(type.amount!.toString()),
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              // ACCEPT/DECLINE BUTTONS FOR PENDING REQUESTS
              if (type.status?.toLowerCase() == 'pending')
                Column(
                  children: [
                    24.sbH,
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _declineRequest(context, type),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red, width: 1),
                              ),
                              child: Center(
                                child: Text(
                                  "Decline",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        16.sbW,
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _acceptRequest(context, type),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  "Accept",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

              32.sbH,
            ],
          ),
        ),
      ),
    );
  }

  // UPDATED METHODS TO PASS CONTEXT TO VIEWMODEL
  void _acceptRequest(BuildContext context, NotificationModel notification) {
    debugPrint("🔥 BUTTON TAPPED: Accept button pressed!");
    debugPrint("🔥 ViewModel: ${viewModel != null ? 'Available' : 'NULL'}");
    Navigator.pop(context);

    if (viewModel != null) {
      debugPrint("🔥 Calling viewModel.acceptFundRequest()");
      viewModel?.acceptFundRequest(context, notification); // Pass context here
    } else {
      debugPrint("❌ ERROR: ViewModel is null!");
    }
  }

  void _declineRequest(BuildContext context, NotificationModel notification) {
    debugPrint("🔥 BUTTON TAPPED: Decline button pressed!");
    debugPrint("🔥 ViewModel: ${viewModel != null ? 'Available' : 'NULL'}");
    Navigator.pop(context);

    if (viewModel != null) {
      debugPrint("🔥 Calling viewModel.declineFundRequest()");
      viewModel?.declineFundRequest(context, notification); // Pass context here
    } else {
      debugPrint("❌ ERROR: ViewModel is null!");
    }
  }
}

// UPDATED showNotificationBottomSheet with viewModel parameter
showNotificationBottomSheet(
    BuildContext context, NotificationModel notificationModel,
    {NotificationsViewModel? viewModel}) {
  debugPrint(
      "🔥 BOTTOM SHEET: Opening with viewModel: ${viewModel != null ? 'Available' : 'NULL'}");

  showModalBottomSheet(
      enableDrag: true,
      isDismissible: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return NotificationBottomSheet(
          type: notificationModel,
          viewModel: viewModel,
        );
      });
}

Color getColor(String c) {
  switch (c) {
    case "pending":
      return Color(0xFFE6BF00);
    default:
      return Color(0xFFE6BF00);
  }
}
