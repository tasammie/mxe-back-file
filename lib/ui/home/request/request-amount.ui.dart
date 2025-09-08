

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/ui/home/request/request.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/initials-widget.dart';
import 'package:mxe_mobile/widgets/input.dart';
import 'package:mxe_mobile/widgets/transaction-pin/bills-pin.dart';
import 'package:mxe_mobile/widgets/transaction-pin/number-input.dart';

class RequestDetailsPage extends StatefulWidget {
  const RequestDetailsPage({Key? key}) : super(key: key);

  @override
  State<RequestDetailsPage> createState() => _RequestDetailsPageState();
}

class _RequestDetailsPageState extends State<RequestDetailsPage> {
  final controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BaseView<RequestViewModel>(
      onModelReady: (model) => model.loadSavedBeneficiary(),
      builder: (context, model, child) {
        // Loading check
        if (model.isLoading || model.selectedBeneficiaryUserName == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: customAppBar("", bgColor: AppColors.bgColor),
          body: Column(
            children: [
              // Header with safe username
              header("Request From ${model.selectedBeneficiaryUserName ?? 'User'}"),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    16.sbH,
                    UserNameWidget(
                      textColor: AppColors.moderateBlue,
                      userFullName: getSafeUserName(model.selectedBeneficiaryUserName ?? 'User'),
                      radius: 22,
                    ),
                    10.sbH,
                    AutoSizeText(
                      "Enter request amount",
                      style: GoogleFonts.plusJakartaSans(
                          color: AppColors.bgContrast,
                          fontWeight: FontWeight.w400,
                          fontSize: 14.sp),
                    ),
                    8.sbH,
                    Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AutoSizeText(
                          "$nairaSign   ",
                          style: GoogleFonts.plusJakartaSans(
                              color: AppColors.bgContrast,
                              fontWeight: FontWeight.w700,
                              fontSize: 18.sp),
                        ),
                        IntrinsicWidth(
                          child: TextField(
                            style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700, fontSize: 32),
                            controller: controller,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration: const InputDecoration(
                              enabledBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              border: InputBorder.none,
                              errorBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                            onChanged: (v) {
                              model.setAmount(v);
                              controller.text = safeFormatPrice(v);
                            },
                          ),
                        ),
                      ],
                    ),
                    NumberInput(
                      onTap: (v) {
                        model.setAmount(v);
                        controller.text = safeFormatPrice(model.amount.toString());
                      },
                      usePinLength: false,
                      onCompleted: (v) {
                        if (v != "1111") {}
                      },
                    ),
                    Input(
                      autofocus: false,
                      prefixText: "",
                      hintText: "Note (Optional)",
                      onChanged: (v) => model.setNarration(v),
                    ),
                    16.sbH,
                    UiButton(
                      text: "Request",
                      onPressed: model.hasValidAmount
                          ? () => showNewTransferPinBottomSheet(context,
                              onCompleted: (c) =>
                                  model.userService.transactionPin = c,
                              onDone: () => model.requestFunds())
                          : null,
                    )
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }

  // Safe username extraction
  String getSafeUserName(String userName) {
    if (userName.isEmpty) {
      return "Unknown User";
    }

    // Check if starts with @ and has more than 1 character
    if (userName.startsWith('@') && userName.length > 1) {
      return userName.substring(1);
    }

    return userName;
  }

  // Safe price formatting
  String safeFormatPrice(String value) {
    try {
      if (value.isEmpty) return "";

      final formatted = formatPrice(value).replaceAll(".00", "");

      // Safe substring - check length first
      if (formatted.length > 1) {
        return formatted.substring(1);
      }

      return formatted;
    } catch (e) {
      debugPrint('Error formatting price: $e');
      return value; // Return original value if formatting fails
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}