import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/deposit/crypto/progressBar.dart';
import 'package:mxe_mobile/ui/home/deposit/deposit.vm.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:qr_flutter/qr_flutter.dart';

class CryptoSendPage extends StatefulWidget {
  final String? cryptoName;
  final String? cryptoSymbol;
  final String? cryptoImageUrl;
  final double? amount;
  const CryptoSendPage({
    Key? key,
    this.cryptoName,
    this.cryptoSymbol,
    this.cryptoImageUrl,
    this.amount,
  }) : super(key: key);

  @override
  State<CryptoSendPage> createState() => _CryptoSendPageState();
}

class _CryptoSendPageState extends State<CryptoSendPage> {
  @override
  Widget build(BuildContext context) {
    return BaseView<DepositViewModel>(
        onModelReady: (model) async {
          debugPrint(
              "🔄 CryptoSendPage onModelReady - Widget crypto: ${widget.cryptoSymbol}");

          // FIRST: Set the crypto from arguments if provided
          if (widget.cryptoSymbol != null && widget.cryptoSymbol!.isNotEmpty) {
            debugPrint(
                "🔄 Setting crypto from navigation arguments: ${widget.cryptoSymbol}");

            await model.setSelectedCrypto(
              cryptoName: widget.cryptoName ?? "Bitcoin",
              cryptoSymbol:
                  widget.cryptoSymbol!, // Use the actual value, not default
              imageUrl: widget.cryptoImageUrl ?? "",
            );

            // Set the amount too
            if (widget.amount != null) {
              model.setAmount(widget.amount!.toString());
            }
          }

          // THEN: Generate deposit address (which will use the correct crypto)
          debugPrint(
              "🔄 About to generate deposit address for: ${model.selectedCryptoSymbol.value}");
          await model.generateDepositAddress();
        },
        builder: (context, model, child) => Scaffold(
              backgroundColor: AppColors.bgColor,
              appBar: customAppBar("", bgColor: AppColors.bgColor, actions: []),
              body: SingleChildScrollView(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      // Header
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0),
                          child: AutoSizeText(
                            "Fund Account",
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              fontSize: 24.sp,
                              color: AppColors.bgContrast,
                            ),
                          ),
                        ),
                      ),
                      24.sbH,
                      ProgressStepIndicator(currentStep: 2),

                      32.sbH,
                      // Single Combined Container
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Amount Display Section
                            Center(
                              child: Column(
                                children: [
                                  Text(
                                    "Amount you will pay",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                  8.sbH,
                                  ValueListenableBuilder(
                                    valueListenable: model.cryptoAmount,
                                    builder: (context, amount, _) => Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          model.formattedCryptoAmount,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.bgContrast,
                                          ),
                                        ),
                                        12.sbW,
                                        GestureDetector(
                                          onTap: model.formattedCryptoAmount
                                                  .isNotEmpty
                                              ? () => _copyToClipboard(
                                                  model.formattedCryptoAmount,
                                                  context)
                                              : null,
                                          child: Icon(
                                            Icons.copy,
                                            size: 18,
                                            color: model.formattedCryptoAmount
                                                    .isNotEmpty
                                                ? AppColors.moderateBlue
                                                : AppColors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  8.sbH,
                                  Text(
                                    "NGN ${model.numAmount.toStringAsFixed(2)}",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            8.sbH,

                            // Address Section
                            Text(
                              "Address",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textLight,
                              ),
                            ),
                            8.sbH,

                            // Address with copy button
                            ValueListenableBuilder(
                              valueListenable: model.depositAddress,
                              builder: (context, address, _) => Container(
                                padding: EdgeInsets.symmetric(
                                    vertical: 0, horizontal: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        address.isNotEmpty
                                            ? address
                                            : "Generating address...",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.bgContrast,
                                        ),
                                      ),
                                    ),
                                    8.sbW,
                                    GestureDetector(
                                      onTap: address.isNotEmpty
                                          ? () =>
                                              _copyToClipboard(address, context)
                                          : null,
                                      child: Icon(
                                        Icons.copy,
                                        size: 20,
                                        color: address.isNotEmpty
                                            ? AppColors.moderateBlue
                                            : AppColors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            24.sbH,

                            // QR Code
                            Center(
                              child: ValueListenableBuilder(
                                valueListenable: model.depositAddress,
                                builder: (context, address, _) =>
                                    address.isNotEmpty
                                        ? Container(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 0, horizontal: 8),
                                            child: QrImageView(
                                              data: address,
                                              version: QrVersions.auto,
                                              size: 224.0,
                                              backgroundColor: Colors.white,
                                            ),
                                          )
                                        : Container(
                                            width: 200,
                                            height: 200,
                                            decoration: BoxDecoration(
                                              color: AppColors.grey
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Center(
                                              child: CircularProgressIndicator(
                                                color: AppColors.moderateBlue,
                                              ),
                                            ),
                                          ),
                              ),
                            ),

                            // Warning Message
                            20.sbH,
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.subtleAccent.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(36),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: AppColors.boldSemantic,
                                    size: 20,
                                  ),
                                  12.sbW,
                                  Expanded(
                                    child: ValueListenableBuilder(
                                      valueListenable:
                                          model.selectedCryptoSymbol,
                                      builder: (context, symbol, _) => Text(
                                        "This address can only be used to receive $symbol.",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.boldSemantic,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // I Have Sent It Button
                            24.sbH,
                            ValueListenableBuilder(
                              valueListenable: model.depositAddress,
                              builder: (context, address, _) => UiButton(
                                text: "I Have Sent It",
                                onPressed: address.isNotEmpty
                                    ? () =>
                                        _proceedToConfirmation(context, model)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),

                      24.sbH,

                      SizedBox(
                          height: MediaQuery.of(context).padding.bottom + 20),
                    ],
                  ),
                ),
              ),
            ));
  }

  void _copyToClipboard(String text, BuildContext context) {
    Clipboard.setData(ClipboardData(text: text));
    Text("Address copied to clipboard");
  }


  void _proceedToConfirmation(BuildContext context, DepositViewModel model) {
    // Navigate to confirmation page with all the data
    Navigator.pushNamed(
      context,
      Routes.cryptoConfirmingPageRoute,
      arguments: {
        'cryptoName': widget.cryptoName,
        'cryptoSymbol': widget.cryptoSymbol,
        'ngnAmount': model.numAmount, 
        'cryptoAmount': model.cryptoAmount.value,
        'formattedCryptoAmount': model.formattedCryptoAmount,
        'exchangeRate': model.exchangeRate.value,
      },
    );
  }

}
