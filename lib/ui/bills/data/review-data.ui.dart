import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/ui/bills/data/data.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import 'package:mxe_mobile/widgets/transaction-pin/bills-pin.dart';
import 'package:mxe_mobile/core/enum/bills-enum.dart';

class ReviewDataPage extends StatefulWidget {
  const ReviewDataPage({Key? key}) : super(key: key);

  @override
  State<ReviewDataPage> createState() => _ReviewDataPageState();
}

class _ReviewDataPageState extends State<ReviewDataPage> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return BaseView<BuyDataViewModel>(
      onModelReady: (m) => m.loadPrevious(),
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar("", bgColor: AppColors.bgColor),
        body: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header('Review Transaction'),
              32.sbH,

              /// Network logo
              Center(
                child: SvgPicture.asset(
                  'assets/images/${_getImageFromProvider(model.selectedProvider.value)}.svg',
                  width: 85.w,
                  height: 85.h,
                  fit: BoxFit.fill,
                  placeholderBuilder: (_) =>
                      const Icon(Icons.signal_cellular_alt, size: 38),
                ),
              ),
              24.sbH,

              /// Amount
              Center(
                child: AutoSizeText(
                  "NGN ${model.amount.formatMoney}",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 24.sp,
                    color: AppColors.bgContrast,
                  ),
                ),
              ),
              8.sbH,
              Center(
                child: AutoSizeText(
                  "Below is your data top-up summary",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w400,
                    fontSize: 14.sp,
                    color: AppColors.textLight,
                  ),
                ),
              ),
              32.sbH,

              /// Details Section
              _reviewRow("Network Provider",
                  model.selectedProvider.value?.displayName ?? "Unknown"),
              _reviewRow("Plan Name",
                  model.selectedPlan.value?.serviceName ?? "Unknown"),
              _reviewRow("Phone Number", model.phone ?? ""),
              _reviewRow("Status", null, widget: const StatusWidget()),
              _reviewRow("Fees", "NGN ${model.amount.formatMoney}"),

              54.sbH,
              UiButton(
                text: _isProcessing ? "Processing..." : "Continue",
                onPressed: _isProcessing
                    ? null
                    : () => showNewTransferPinBottomSheet(
                          context,
                          onCompleted: (pin) =>
                              model.userService.transactionPin = pin,
                          onDone: () async {
                            if (_isProcessing) return;

                            // ✅ Check if widget is still mounted before calling setState
                            if (mounted) {
                              setState(() {
                                _isProcessing = true;
                              });
                            }

                            try {
                              final success = await model.purchaseData();
                              if (!success) {
                                showCustomToast(
                                    "Transaction failed. Please try again.");
                              }
                            } catch (e) {
                              debugPrint(
                                  "❌ Error in transaction completion: $e");
                              showCustomToast(
                                  "Transaction failed. Please try again.");
                            } finally {
                              // ✅ Check if widget is still mounted before calling setState
                              if (mounted) {
                                setState(() {
                                  _isProcessing = false;
                                });
                              }
                            }
                          },
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper for rows
  /// Helper for rows - FIXED VERSION
  /// Helper for rows - FIXED VERSION
  Widget _reviewRow(String title, String? value, {Widget? widget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment:
                CrossAxisAlignment.start, // Allow multi-line alignment
            children: [
              // Left side - Title (fixed width)
              SizedBox(
                width: 100.w, // Fixed width for consistency
                child: AutoSizeText(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w400,
                      fontSize: 12.sp,
                      color: AppColors.textLight),
                  maxLines: 2, // Allow title to wrap if needed
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              8.sbW, // Small spacing

              // Right side - Value (flexible width)
              widget != null
                  ? widget! // Don't expand the widget (like StatusWidget)
                  : Expanded(
                      child: AutoSizeText(
                        value ?? "",
                        style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 16.sp,
                            color: AppColors.bgContrast),
                        textAlign: TextAlign.end, // Align to right
                        maxLines: 3, // Allow plan names to wrap
                        minFontSize: 12, // Minimum font size for readability
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
            ],
          ),
          8.sbH, // Small spacing before divider
          const Divider(),
        ],
      ),
    );
  }

  ///
  ///
  // Widget _reviewRow(String title, String? value, {Widget? widget}) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 16.0),
  //     child: Column(
  //       children: [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             AutoSizeText(
  //               title,
  //               style: GoogleFonts.plusJakartaSans(
  //                   fontWeight: FontWeight.w400,
  //                   fontSize: 12.sp,
  //                   color: AppColors.textLight),
  //             ),
  //             widget ??
  //                 AutoSizeText(
  //                   value ?? "",
  //                   style: GoogleFonts.plusJakartaSans(
  //                       fontWeight: FontWeight.w700,
  //                       fontSize: 16.sp,
  //                       color: AppColors.bgContrast),
  //                 ),
  //           ],
  //         ),
  //         const Divider(),
  //       ],
  //     ),
  //   );
  // }

  /// Get SVG image name from provider
  String _getImageFromProvider(BillService? provider) {
    if (provider == null) return "unknown";
    final meta = networkMetas.firstWhere(
      (e) => e.key.toUpperCase() == provider.displayName.toUpperCase().trim(),
      orElse: () =>
          NetworkMeta(key: "UNKNOWN", image: "unknown", color: Colors.grey),
    );
    return meta.image;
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
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            height: 12,
            width: 12,
            decoration: const BoxDecoration(
              color: AppColors.moderateBlue,
              shape: BoxShape.circle,
            ),
          ),
          8.sbW,
          Text(
            "Unpaid",
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.moderateBlue,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
