// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/bills/electricity/electricity.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/appbar.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/widgets/header-widget.dart';
// import 'package:mxe_mobile/widgets/transaction-pin/bills-pin.dart';
// import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

// class ReviewElectricityPage extends StatefulWidget {
//   const ReviewElectricityPage({Key? key}) : super(key: key);

//   @override
//   State<ReviewElectricityPage> createState() => _ReviewElectricityPageState();
// }

// class _ReviewElectricityPageState extends State<ReviewElectricityPage> {
//   @override
//   Widget build(BuildContext context) {
//     return BaseView<BuyElectricityViewModel>(
//       onModelReady: (m) => m.get(), // Load saved data when page opens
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
//               Center(
//                 child: _buildProviderImage(model),
//               ),
//               24.sbH,
//               Center(
//                 child: AutoSizeText(
//                   "NGN ${model.amount.formatMoney}",
//                   style: GoogleFonts.plusJakartaSans(
//                       fontWeight: FontWeight.w700,
//                       fontSize: 24.sp,
//                       color: AppColors.bgContrast),
//                 ),
//               ),
//               8.sbH,
//               Center(
//                 child: AutoSizeText(
//                   "Below is your electricity unit purchase summary",
//                   style: GoogleFonts.plusJakartaSans(
//                       fontWeight: FontWeight.w400,
//                       fontSize: 14.sp,
//                       color: AppColors.textLight),
//                 ),
//               ),
//               32.sbH,
//               _buildDetailRow("Network Provider", _getProviderName(model)),
//               _buildDetailRow("Meter No", "${model.meterNo}"),
//               if (model.customerName != null)
//                 _buildDetailRow("Customer Name", model.customerName!),
//               _buildDetailRow("Merchant Plan", model.merchantPlan),
//               _buildDetailRow("Status", null,
//                   customValue: const StatusWidget()),
//               _buildDetailRow("Amount", "NGN ${model.amount.formatMoney}"),
//               54.sbH,
//               UiButton(
//                 text: "Continue",
//                 onPressed: model.isFormValid && !model.isLoading
//                     ? () => showNewTransferPinBottomSheet(
//                           context,
//                           onCompleted: (pin) =>
//                               model.userService.transactionPin = pin,
//                           onDone: () async {
//                             final success = await model.purchaseElectricity();
//                             if (!success) {
//                               // Error handling is done in the view model
//                               // UI will show error toast/dialog automatically
//                             }
//                             // Navigation to success page is handled in the view model
//                           },
//                         )
//                     : null,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildProviderImage(BuyElectricityViewModel model) {
//     // Try to show legacy provider image first, then fallback to generic icon
//     if (model.selectedVariation?.image != null) {
//       return Image.asset(
//         "electricity/${model.selectedVariation!.image}".png,
//         width: 85.w,
//         height: 85.h,
//         fit: BoxFit.fill,
//         errorBuilder: (context, error, stackTrace) => _buildFallbackIcon(),
//       );
//     } else {
//       return _buildFallbackIcon();
//     }
//   }

//   Widget _buildFallbackIcon() {
//     return Container(
//       width: 85.w,
//       height: 85.h,
//       decoration: BoxDecoration(
//         color: AppColors.moderateBlue.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Icon(
//         Icons.flash_on,
//         size: 40,
//         color: AppColors.moderateBlue,
//       ),
//     );
//   }

//   String _getProviderName(BuyElectricityViewModel model) {
//     return model.selectedProvider.value?.displayName ??
//         model.selectedVariation?.title ??
//         'Unknown Provider';
//   }

//   Widget _buildDetailRow(String label, String? value, {Widget? customValue}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               AutoSizeText(
//                 label,
//                 style: GoogleFonts.plusJakartaSans(
//                     fontWeight: FontWeight.w400,
//                     fontSize: 12.sp,
//                     color: AppColors.textLight),
//               ),
//               customValue ??
//                   AutoSizeText(
//                     value ?? '',
//                     style: GoogleFonts.plusJakartaSans(
//                         fontWeight: FontWeight.w700,
//                         fontSize: 16.sp,
//                         color: AppColors.bgContrast),
//                   ),
//             ],
//           ),
//           const Divider()
//         ],
//       ),
//     );
//   }
// }

// class StatusWidget extends StatelessWidget {
//   const StatusWidget({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//           color: AppColors.unpaidStatusBg,
//           borderRadius: BorderRadius.circular(12)),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             height: 12,
//             width: 12,
//             decoration: const BoxDecoration(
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
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/bills/electricity/electricity.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/transaction-pin/bills-pin.dart';
import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

class ReviewElectricityPage extends StatefulWidget {
  const ReviewElectricityPage({Key? key}) : super(key: key);

  @override
  State<ReviewElectricityPage> createState() => _ReviewElectricityPageState();
}

class _ReviewElectricityPageState extends State<ReviewElectricityPage> {
  @override
  Widget build(BuildContext context) {
    return BaseView<BuyElectricityViewModel>(
      onModelReady: (m) => m.get(), // Load saved data when page opens
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar(
          "",
          bgColor: AppColors.bgColor,
        ),
        body: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header('Review Transaction'),
                32.sbH,
                Center(
                  child: _buildProviderImage(model),
                ),
                24.sbH,
                Center(
                  child: AutoSizeText(
                    "NGN ${model.amount.formatMoney}",
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 24.sp,
                        color: AppColors.bgContrast),
                  ),
                ),
                8.sbH,
                Center(
                  child: AutoSizeText(
                    "Below is your electricity unit purchase summary",
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w400,
                        fontSize: 14.sp,
                        color: AppColors.textLight),
                  ),
                ),
                32.sbH,
                _buildDetailRow("Network Provider", _getProviderName(model)),
                _buildDetailRow("Meter No", "${model.meterNo}"),
                if (model.customerName != null)
                  _buildDetailRow("Customer Name", model.customerName!),
                _buildDetailRow("Merchant Plan", model.merchantPlan),
                _buildDetailRow("Status", null,
                    customValue: const StatusWidget()),
                _buildDetailRow("Amount", "NGN ${model.amount.formatMoney}"),
                54.sbH,
                // UiButton(
                //   text: "Continue",
                //   onPressed: model.isFormValid && !model.isLoading
                //       ? () => showNewTransferPinBottomSheet(
                //             context,
                //             onCompleted: (pin) =>
                //                 model.userService.transactionPin = pin,
                //             onDone: () async {
                //               final success = await model.purchaseElectricity();
                //               if (!success) {
                //                 // Error handling is done in the view model
                //                 // UI will show error toast/dialog automatically
                //               }
                //               // Navigation to success page is handled in the view model
                //             },
                //           )
                //       : null,
                // ),
                UiButton(
                  text: model.isLoading
                      ? "Processing..."
                      : "Continue", // Show loading text
                  onPressed: model.isFormValid && !model.isLoading
                      ? () => showNewTransferPinBottomSheet(
                            context,
                            onCompleted: (pin) =>
                                model.userService.transactionPin = pin,
                            onDone: () async {
                              final success = await model.purchaseElectricity();
                              if (!success) {
                                // Error handling is done in the view model
                                // UI will show error toast/dialog automatically
                              }
                              // Navigation to success page is handled in the view model
                            },
                          )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProviderImage(BuyElectricityViewModel model) {
    // Try to show legacy provider image first, then fallback to generic icon
    if (model.selectedVariation?.image != null) {
      return Image.asset(
        "electricity/${model.selectedVariation!.image}".png,
        width: 85.w,
        height: 85.h,
        fit: BoxFit.fill,
        errorBuilder: (context, error, stackTrace) => _buildFallbackIcon(),
      );
    } else {
      return _buildFallbackIcon();
    }
  }

  Widget _buildFallbackIcon() {
    return Container(
      width: 85.w,
      height: 85.h,
      decoration: BoxDecoration(
        color: AppColors.moderateBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.flash_on,
        size: 40,
        color: AppColors.moderateBlue,
      ),
    );
  }

  String _getProviderName(BuyElectricityViewModel model) {
    return model.selectedProvider.value?.displayName ??
        model.selectedVariation?.title ??
        'Unknown Provider';
  }

  Widget _buildDetailRow(String label, String? value, {Widget? customValue}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AutoSizeText(
                label,
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w400,
                    fontSize: 12.sp,
                    color: AppColors.textLight),
              ),
              customValue ??
                  AutoSizeText(
                    value ?? '',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                        color: AppColors.bgContrast),
                  ),
            ],
          ),
          const Divider()
        ],
      ),
    );
  }
}

class StatusWidget extends StatelessWidget {
  const StatusWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: AppColors.unpaidStatusBg,
          borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 12,
            width: 12,
            decoration: const BoxDecoration(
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
