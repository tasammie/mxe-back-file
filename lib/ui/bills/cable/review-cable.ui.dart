// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/bills/cable/cable.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/appbar.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/widgets/header-widget.dart';
// import 'package:mxe_mobile/widgets/transaction-pin/bills-pin.dart';
// import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

// class ReviewCablePage extends StatefulWidget {
//   const ReviewCablePage({Key? key}) : super(key: key);

//   @override
//   State<ReviewCablePage> createState() => _ReviewCablePageState();
// }

// class _ReviewCablePageState extends State<ReviewCablePage> {
//   @override
//   Widget build(BuildContext context) {
//     return BaseView<PayCableViewModel>(
//       onModelReady: (m) => m.loadPrevious(),
//       builder: (context, model, child) => Scaffold(
//         backgroundColor: AppColors.bgColor,
//         appBar: customAppBar(
//           "",
//           bgColor: AppColors.bgColor,
//         ),
//         body: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               header('Review Transaction'),
//               32.sbH,
//               // Provider Logo - Updated to use API provider
//               ValueListenableBuilder(
//                 valueListenable: model.selectedProvider,
//                 builder: (context, provider, _) => Center(
//                   child: provider != null
//                       ? Container(
//                           width: 85.w,
//                           height: 85.h,
//                           decoration: BoxDecoration(
//                             color: Colors.grey.shade200,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Center(
//                             child: Text(
//                               provider.displayName
//                                       ?.substring(0, 3)
//                                       .toUpperCase() ??
//                                   'N/A',
//                               style: GoogleFonts.plusJakartaSans(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 20.sp,
//                               ),
//                             ),
//                           ),
//                         )
//                       : Container(
//                           width: 85.w,
//                           height: 85.h,
//                           color: Colors.grey.shade300,
//                         ),
//                 ),
//               ),
//               24.sbH,
//               // Amount Display - Updated to use selected plan amount
//               ValueListenableBuilder(
//                 valueListenable: model.selectedPlan,
//                 builder: (context, selectedPlan, _) => Center(
//                   child: AutoSizeText(
//                     "NGN ${(selectedPlan?.servicePrice ?? model.amount).formatMoney}",
//                     style: GoogleFonts.plusJakartaSans(
//                         fontWeight: FontWeight.w700,
//                         fontSize: 24.sp,
//                         color: AppColors.bgContrast),
//                   ),
//                 ),
//               ),
//               8.sbH,
//               Center(
//                 child: AutoSizeText(
//                   "Below is your subscription summary",
//                   style: GoogleFonts.plusJakartaSans(
//                       fontWeight: FontWeight.w400,
//                       fontSize: 14.sp,
//                       color: AppColors.textLight),
//                 ),
//               ),
//               32.sbH,
//               // Cable Provider Info - Updated
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                 child: Column(
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         AutoSizeText(
//                           "Cable Provider",
//                           style: GoogleFonts.plusJakartaSans(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 12.sp,
//                               color: AppColors.textLight),
//                         ),
//                         ValueListenableBuilder(
//                           valueListenable: model.selectedProvider,
//                           builder: (context, provider, _) => AutoSizeText(
//                             provider?.displayName ?? "N/A",
//                             style: GoogleFonts.plusJakartaSans(
//                                 fontWeight: FontWeight.w700,
//                                 fontSize: 16.sp,
//                                 color: AppColors.bgContrast),
//                           ),
//                         ),
//                       ],
//                     ),
//                     Divider()
//                   ],
//                 ),
//               ),
//               // Plan Info - Added
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                 child: Column(
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         AutoSizeText(
//                           "Plan",
//                           style: GoogleFonts.plusJakartaSans(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 12.sp,
//                               color: AppColors.textLight),
//                         ),
//                         ValueListenableBuilder(
//                           valueListenable: model.selectedPlan,
//                           builder: (context, plan, _) => Flexible(
//                             child: AutoSizeText(
//                               plan?.serviceName ?? "N/A",
//                               style: GoogleFonts.plusJakartaSans(
//                                   fontWeight: FontWeight.w700,
//                                   fontSize: 16.sp,
//                                   color: AppColors.bgContrast),
//                               textAlign: TextAlign.right,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     Divider()
//                   ],
//                 ),
//               ),
//               // Smart Card Info
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                 child: Column(
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         AutoSizeText(
//                           "Smart Card No",
//                           style: GoogleFonts.plusJakartaSans(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 12.sp,
//                               color: AppColors.textLight),
//                         ),
//                         AutoSizeText(
//                           "${model.smartCard ?? 'N/A'}",
//                           style: GoogleFonts.plusJakartaSans(
//                               fontWeight: FontWeight.w700,
//                               fontSize: 16.sp,
//                               color: AppColors.bgContrast),
//                         ),
//                       ],
//                     ),
//                     Divider()
//                   ],
//                 ),
//               ),
//               // Status Info
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                 child: Column(
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         AutoSizeText(
//                           "Status",
//                           style: GoogleFonts.plusJakartaSans(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 12.sp,
//                               color: AppColors.textLight),
//                         ),
//                         StatusWidget()
//                       ],
//                     ),
//                     Divider()
//                   ],
//                 ),
//               ),
//               // Amount/Fees Info - Updated
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                 child: Column(
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         AutoSizeText(
//                           "Amount",
//                           style: GoogleFonts.plusJakartaSans(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 12.sp,
//                               color: AppColors.textLight),
//                         ),
//                         ValueListenableBuilder(
//                           valueListenable: model.selectedPlan,
//                           builder: (context, selectedPlan, _) => AutoSizeText(
//                             "NGN ${(selectedPlan?.servicePrice ?? model.amount).formatMoney}",
//                             style: GoogleFonts.plusJakartaSans(
//                                 fontWeight: FontWeight.w700,
//                                 fontSize: 16.sp,
//                                 color: AppColors.bgContrast),
//                           ),
//                         ),
//                       ],
//                     ),
//                     Divider()
//                   ],
//                 ),
//               ),
//               54.sbH,
//               // Purchase Button - Updated to use actual purchase method
//               ValueListenableBuilder(
//                 valueListenable: model.isLoading
//                     ? ValueNotifier(true)
//                     : ValueNotifier(false),
//                 builder: (context, isLoading, _) => UiButton(
//                   text: isLoading ? "Processing..." : "Continue",
//                   onPressed: isLoading
//                       ? null
//                       : () => showNewTransferPinBottomSheet(
//                             context,
//                             onCompleted: (pin) {
//                               // Store the PIN
//                               model.userService.transactionPin = pin;
//                               debugPrint(
//                                   "🔐 Transaction PIN set in review screen");
//                             },
//                             onDone: () async {
//                               debugPrint(
//                                   "🚀 PIN entered, executing purchase...");
//                               // Execute the actual purchase - it handles its own success/failure
//                               await model.purchaseCable();
//                               // Don't navigate here - purchaseCable() handles success navigation
//                               debugPrint("✅ Purchase process completed");
//                             },
//                           ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class StatusWidget extends StatelessWidget {
//   const StatusWidget({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//           color: AppColors.unpaidStatusBg,
//           borderRadius: BorderRadius.circular(12)),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             height: 12,
//             width: 12,
//             decoration: BoxDecoration(
//                 color: AppColors.moderateBlue, shape: BoxShape.circle),
//           ),
//           8.sbW,
//           Text(
//             "Unpaid",
//             style: GoogleFonts.plusJakartaSans(
//                 color: AppColors.moderateBlue,
//                 fontSize: 16,
//                 fontWeight: FontWeight.w700),
//           )
//         ],
//       ),
//     );
//   }
// }

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/bills/cable/cable.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/transaction-pin/bills-pin.dart';
import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

class ReviewCablePage extends StatefulWidget {
  const ReviewCablePage({Key? key}) : super(key: key);

  @override
  State<ReviewCablePage> createState() => _ReviewCablePageState();
}

class _ReviewCablePageState extends State<ReviewCablePage> {
  @override
  Widget build(BuildContext context) {
    return BaseView<PayCableViewModel>(
      onModelReady: (m) => m.loadPrevious(),
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar(
          "",
          bgColor: AppColors.bgColor,
        ),
        body: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header('Review Transaction'),
              32.sbH,
              // Provider Logo - Updated to use API provider with image

              ValueListenableBuilder(
                valueListenable: model.selectedProvider,
                builder: (context, provider, _) {
                  if (provider == null) {
                    return Container(
                      width: 85.w,
                      height: 85.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.cable, size: 30),
                    );
                  }

                  // Find matching cable meta exactly like airtime does
                  final meta = cableMetas.firstWhere(
                    (e) =>
                        e.key.toUpperCase() ==
                        provider.displayName?.toUpperCase().trim(),
                    orElse: () => CableMeta(
                      key: "UNKNOWN",
                      image: "cable",
                      color: Colors.grey,
                    ),
                  );

                  return Center(
                    child: Container(
                      width: 85.w,
                      height: 85.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/${meta.image}.png', // Use .png like the main UI
                          width: 85.w,
                          height: 85.h,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 85.w,
                              height: 85.h,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  provider.displayName
                                          ?.substring(0, 3)
                                          .toUpperCase() ??
                                      'N/A',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20.sp,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),

              // ValueListenableBuilder(
              //   valueListenable: model.selectedProvider,
              //   builder: (context, provider, _) {
              //     if (provider == null) {
              //       return Container(
              //         width: 85.w,
              //         height: 85.h,
              //         color: Colors.grey.shade300,
              //       );
              //     }

              //     // Find matching cable meta like airtime does
              //     final meta = cableMetas.firstWhere(
              //       (e) =>
              //           e.key.toUpperCase() ==
              //           provider.displayName?.toUpperCase().trim(),
              //       orElse: () => CableMeta(
              //         key: "UNKNOWN",
              //         image: "cable",
              //         color: Colors.grey,
              //       ),
              //     );

              //     return Center(
              //       child: SvgPicture.asset(
              //         'assets/images/${meta.image}.svg',
              //         width: 85.w,
              //         height: 85.h,
              //         fit: BoxFit.fill,
              //         placeholderBuilder: (_) => Container(
              //           width: 85.w,
              //           height: 85.h,
              //           decoration: BoxDecoration(
              //             color: Colors.grey.shade200,
              //             borderRadius: BorderRadius.circular(12),
              //           ),
              //           child: Center(
              //             child: Text(
              //               provider.displayName
              //                       ?.substring(0, 3)
              //                       .toUpperCase() ??
              //                   'N/A',
              //               style: GoogleFonts.plusJakartaSans(
              //                 fontWeight: FontWeight.bold,
              //                 fontSize: 20.sp,
              //               ),
              //             ),
              //           ),
              //         ),
              //       ),
              //     );
              //   },
              // ),

              24.sbH,
              // Amount Display - Updated to use selected plan amount
              ValueListenableBuilder(
                valueListenable: model.selectedPlan,
                builder: (context, selectedPlan, _) => Center(
                  child: AutoSizeText(
                    "NGN ${(selectedPlan?.servicePrice ?? model.amount).formatMoney}",
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 24.sp,
                        color: AppColors.bgContrast),
                  ),
                ),
              ),
              8.sbH,
              Center(
                child: AutoSizeText(
                  "Below is your subscription summary",
                  style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w400,
                      fontSize: 14.sp,
                      color: AppColors.textLight),
                ),
              ),
              32.sbH,
              // Cable Provider Info - Updated
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AutoSizeText(
                          "Cable Provider",
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                              color: AppColors.textLight),
                        ),
                        ValueListenableBuilder(
                          valueListenable: model.selectedProvider,
                          builder: (context, provider, _) => AutoSizeText(
                            provider?.displayName ?? "N/A",
                            style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 16.sp,
                                color: AppColors.bgContrast),
                          ),
                        ),
                      ],
                    ),
                    Divider()
                  ],
                ),
              ),
              // Plan Info - Added
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AutoSizeText(
                          "Plan",
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                              color: AppColors.textLight),
                        ),
                        ValueListenableBuilder(
                          valueListenable: model.selectedPlan,
                          builder: (context, plan, _) => Flexible(
                            child: AutoSizeText(
                              plan?.serviceName ?? "N/A",
                              style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16.sp,
                                  color: AppColors.bgContrast),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider()
                  ],
                ),
              ),
              // Smart Card Info
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AutoSizeText(
                          "Smart Card No",
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                              color: AppColors.textLight),
                        ),
                        AutoSizeText(
                          "${model.smartCard ?? 'N/A'}",
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              fontSize: 16.sp,
                              color: AppColors.bgContrast),
                        ),
                      ],
                    ),
                    Divider()
                  ],
                ),
              ),
              // Status Info
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AutoSizeText(
                          "Status",
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                              color: AppColors.textLight),
                        ),
                        StatusWidget()
                      ],
                    ),
                    Divider()
                  ],
                ),
              ),
              // Amount/Fees Info - Updated
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AutoSizeText(
                          "Amount",
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                              color: AppColors.textLight),
                        ),
                        ValueListenableBuilder(
                          valueListenable: model.selectedPlan,
                          builder: (context, selectedPlan, _) => AutoSizeText(
                            "NGN ${(selectedPlan?.servicePrice ?? model.amount).formatMoney}",
                            style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 16.sp,
                                color: AppColors.bgContrast),
                          ),
                        ),
                      ],
                    ),
                    Divider()
                  ],
                ),
              ),
              54.sbH,
              // Purchase Button - Updated to use actual purchase method
              ValueListenableBuilder(
                valueListenable: model.isLoading
                    ? ValueNotifier(true)
                    : ValueNotifier(false),
                builder: (context, isLoading, _) => UiButton(
                  text: isLoading ? "Processing..." : "Continue",
                  onPressed: isLoading
                      ? null
                      : () => showNewTransferPinBottomSheet(
                            context,
                            onCompleted: (pin) {
                              // Store the PIN
                              model.userService.transactionPin = pin;
                              debugPrint(
                                  "🔐 Transaction PIN set in review screen");
                            },
                            onDone: () async {
                              debugPrint(
                                  "🚀 PIN entered, executing purchase...");
                              // Execute the actual purchase - it handles its own success/failure
                              await model.purchaseCable();
                              // Don't navigate here - purchaseCable() handles success navigation
                              debugPrint("✅ Purchase process completed");
                            },
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatusWidget extends StatelessWidget {
  const StatusWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: AppColors.unpaidStatusBg,
          borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 12,
            width: 12,
            decoration: BoxDecoration(
                color: AppColors.moderateBlue, shape: BoxShape.circle),
          ),
          8.sbW,
          Text(
            "Unpaid",
            style: GoogleFonts.plusJakartaSans(
                color: AppColors.moderateBlue,
                fontSize: 16,
                fontWeight: FontWeight.w700),
          )
        ],
      ),
    );
  }
}
