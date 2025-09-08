import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/enum/eSchedule.dart';
import 'package:mxe_mobile/core/model/request/schedule_payment.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/profile/schedule-payment/schedule-payment.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';

class SchedulePaymentListPage extends StatefulWidget {
  const SchedulePaymentListPage({Key? key}) : super(key: key);

  @override
  State<SchedulePaymentListPage> createState() =>
      _SchedulePaymentListPageState();
}

class _SchedulePaymentListPageState extends State<SchedulePaymentListPage> {
  @override
  Widget build(BuildContext context) {
    return BaseView<SchedulePaymentViewModel>(
      onModelReady: (model) => model.fetchUserScheduledPayments(),
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar(
          "",
          bgColor: AppColors.bgColor,
        ),
        body: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header("Scheduled Payment", usePadding: false),
              24.sbH,
              ValueListenableBuilder<List<ScheduledPayment>>(
                valueListenable: model.scheduledPayments,
                builder: (context, schedules, _) {
                  if (model.isLoadingSchedules.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (schedules.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 50),
                        child: Text("No scheduled payments found."),
                      ),
                    );
                  }

                  return Column(
                    children: schedules.map((payment) {
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            Routes.editSchedulePaymentRoute,
                            arguments: payment.id,
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Use lowercase image asset with fallback
                              ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Image.asset(
                                  // fallback to placeholder if missing
                                  _getProviderLogo(payment.provider),
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.image_not_supported,
                                    size: 48,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              20.sbW,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AutoSizeText(
                                      payment.provider.toCapitalized(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle.labelMdBold,
                                    ),
                                    4.sbH,
                                    AutoSizeText(
                                      "Frequency - Every ${payment.duration.toCapitalized()}",
                                      style: AppTextStyle.labelSmRegular
                                          .copyWith(color: AppColors.textLight),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              24.sbH,
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  children: [],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getProviderLogo(String provider) {
    switch (provider.toLowerCase()) {
      case 'dstv':
        return 'assets/images/dstv.png';
      case 'gotv':
        return 'assets/images/gotv.png';
      case 'startimes':
        return 'assets/images/startimes.png';
      case 'ikedc':
      case 'ekedc':
      case 'eedc': // ✅ Add EEDC support
        return 'assets/images/electricity/ekedc.png';
      case 'phcn':
        return 'assets/images/electricity/phcn.png';
      default:
        // ✅ Use a provider icon instead of missing cable.png
        return 'assets/images/provider_default.png'; // Create this file
    }
  }

  // String _getProviderLogo(String provider) {
  //   switch (provider.toLowerCase()) {
  //     case 'dstv':
  //       return 'dstv'.png;
  //     case 'gotv':
  //       return 'gotv'.png;
  //     case 'startimes':
  //       return 'startimes'.png;
  //     case 'ikedc':
  //     case 'ekedc':
  //       return 'electricity/ekedc'.png;
  //     default:
  //       return 'cable'.png;
  //   }
  // }
}
