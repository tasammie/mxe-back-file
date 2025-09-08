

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
