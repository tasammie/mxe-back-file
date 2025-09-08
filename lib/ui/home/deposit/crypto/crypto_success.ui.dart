
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/deposit/crypto/progressBar.dart';
import 'package:mxe_mobile/ui/home/deposit/deposit.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';

class CryptoSuccessPage extends StatefulWidget {
  final String? cryptoName;
  final String? cryptoSymbol;
  final String? cryptoImageUrl;
  final double? ngnAmount;
  final double? cryptoAmount;
  final double? exchangeRate;
  final String? formattedCryptoAmount;
  final String? formattedExchangeRate;

  const CryptoSuccessPage({
    Key? key,
    this.cryptoName,
    this.cryptoSymbol,
    this.cryptoImageUrl,
    this.ngnAmount,
    this.cryptoAmount,
    this.exchangeRate,
    this.formattedCryptoAmount,
    this.formattedExchangeRate,
  }) : super(key: key);

  @override
  State<CryptoSuccessPage> createState() => _CryptoSuccessPageState();
}

class _CryptoSuccessPageState extends State<CryptoSuccessPage> {
  // Variables to store actual amounts from navigation
  double? actualNgnAmount;
  String? actualFormattedCryptoAmount;

  @override
  void initState() {
    super.initState();
    debugPrint("🎉 CryptoSuccessPage received:");
    debugPrint("  cryptoName: ${widget.cryptoName}");
    debugPrint("  cryptoSymbol: ${widget.cryptoSymbol}");
    debugPrint("  ngnAmount: ${widget.ngnAmount}");
    debugPrint("  formattedCryptoAmount: ${widget.formattedCryptoAmount}");
  }

 @override
void didChangeDependencies() {
  super.didChangeDependencies();

  // Extract arguments from navigation
  final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

  if (args != null) {
    actualNgnAmount = args['ngnAmount'] as double?;
    actualFormattedCryptoAmount = args['formattedCryptoAmount'] as String?;
    
    // Debug print to verify values
    debugPrint("🎉 Success page received arguments:");
    debugPrint("  NGN Amount: $actualNgnAmount");
    debugPrint("  Crypto Amount: $actualFormattedCryptoAmount");
  } else {
    // Fallback to widget arguments
    actualNgnAmount = widget.ngnAmount;
    actualFormattedCryptoAmount = widget.formattedCryptoAmount;
    
    debugPrint("⚠️ Using widget properties as fallback:");
    debugPrint("  NGN Amount: $actualNgnAmount");
    debugPrint("  Crypto Amount: $actualFormattedCryptoAmount");
  }
}
  @override
  Widget build(BuildContext context) {
    return BaseView<DepositViewModel>(
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar("", bgColor: AppColors.bgColor),
        body: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              // Header
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: AutoSizeText(
                    "Deposit Confirmed",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 24.sp,
                      color: AppColors.bgContrast,
                    ),
                  ),
                ),
              ),
              24.sbH,
              ProgressStepIndicator(currentStep: 3),
              20.sbH,

              Container(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Success SVG Icon
                    SvgPicture.asset(
                      'success'.svg,
                      width: 320,
                      height: 270,
                    ),

                    30.sbH,

                    // Success Message with ACTUAL transaction amount
                    Text(
                      "Your account has been funded with:",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        color: AppColors.black,
                      ),
                    ),
                    16.sbH,
                    Text(
                      "NGN ${actualNgnAmount?.toStringAsFixed(2) ?? '0.00'}",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: AppColors.bgContrast,
                      ),
                    ),
                    12.sbH,
                    // Show crypto equivalent if available
                    if (actualFormattedCryptoAmount != null &&
                        actualFormattedCryptoAmount!.isNotEmpty)
                      Text(
                        "($actualFormattedCryptoAmount)",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textLight,
                        ),
                      ),
                  ],
                ),
              ),

              // Action Buttons
              Column(
                children: [
                  UiButton(
                    text: "Continue",
                    onPressed: () => _navigateToHome(context, model),
                  ),
                  16.sbH,
                  GestureDetector(
                    onTap: () => _viewTransactionDetails(context, model),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      decoration: BoxDecoration(
                        color: AppColors.subtleAccent.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                        // border: Border.all(
                        //   color: AppColors.moderateBlue.withOpacity(0.3),
                        // ),
                      ),
                      child: Center(
                        child: Text(
                          "View Transaction Details",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.boldSemantic,
                          ),
                        ),
                      ),
                    ),
                  ),
                  32.sbH,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToHome(BuildContext context, DepositViewModel model) {
    // Reset the deposit state
    model.resetCryptoState();

    // Navigate to home or dashboard
    Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.homeRoute, // or your main dashboard route
      (route) => false,
    );
  }

  void _viewTransactionDetails(BuildContext context, DepositViewModel model) {
    // Navigate to transaction details page
    // Navigator.pushNamed(
    //   context,
    //   Routes.transactionDetailsPageRoute,
    //   arguments: {
    //     'transactionId': model.transactionId.value,
    //     'amount': actualNgnAmount,
    //     'crypto': widget.cryptoSymbol,
    //     'cryptoAmount': widget.cryptoAmount,
    //     'status': 'completed',
    //     'type': 'deposit',
    //   },
    // );
  }
}
