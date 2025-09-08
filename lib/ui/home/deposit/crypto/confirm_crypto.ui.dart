
import 'dart:async';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/deposit/crypto/progressBar.dart';
import 'package:mxe_mobile/ui/home/deposit/deposit.vm.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';

class CryptoConfirmingPage extends StatefulWidget {
  final String? cryptoName;
  final String? cryptoSymbol;
  final String? cryptoImageUrl;
  final double? ngnAmount;
  final double? cryptoAmount;
  final double? exchangeRate;
  final String? depositAddress;
  final String? formattedCryptoAmount;
  final String? formattedExchangeRate;

  const CryptoConfirmingPage({
    Key? key,
    this.cryptoName,
    this.cryptoSymbol,
    this.cryptoImageUrl,
    this.ngnAmount,
    this.cryptoAmount,
    this.exchangeRate,
    this.depositAddress,
    this.formattedCryptoAmount,
    this.formattedExchangeRate,
  }) : super(key: key);

  @override
  State<CryptoConfirmingPage> createState() => _CryptoConfirmingPageState();
}

class _CryptoConfirmingPageState extends State<CryptoConfirmingPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;
  late AnimationController _slidingAnimationController;
  late Animation<double> _slidingAnimation;
  int _countdown = 30;
  late Timer _timer;

  @override
  void initState() {
    super.initState();

    // Debug: Print received arguments
    debugPrint("🔄 CryptoConfirmingPage received:");
    debugPrint("  cryptoName: ${widget.cryptoName}");
    debugPrint("  cryptoSymbol: ${widget.cryptoSymbol}");
    debugPrint("  ngnAmount: ${widget.ngnAmount}");
    debugPrint("  cryptoAmount: ${widget.cryptoAmount}");
    debugPrint("  formattedCryptoAmount: ${widget.formattedCryptoAmount}");

    _setupAnimations();
    _startCountdown();
  }

  void _setupAnimations() {
    // Main progress animation (30 seconds)
    _animationController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.linear,
    ));

    // Sliding animation (repeats every 2 seconds)
    _slidingAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _slidingAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slidingAnimationController,
      curve: Curves.easeInOut,
    ));

    _animationController.forward();
    _slidingAnimationController.repeat(reverse: true); // Bouncing effect
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        timer.cancel();
        _simulateTransactionConfirmation();
      }
    });
  }

  void _simulateTransactionConfirmation() {
    // CRITICAL FIX: Get arguments right here when we need them
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    debugPrint("🔍 Getting arguments at confirmation time: $args");

    // Use arguments if available, otherwise fall back to widget properties
    final argsToPass = args ??
        {
          'ngnAmount': widget.ngnAmount,
          'formattedCryptoAmount': widget.formattedCryptoAmount,
          'cryptoName': widget.cryptoName,
          'cryptoSymbol': widget.cryptoSymbol,
        };

    debugPrint("🎉 Passing to success page: $argsToPass");

    // Simulate successful transaction after countdown
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          Routes.cryptoSuccessPageRoute,
          arguments: argsToPass,
        );
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _slidingAnimationController.dispose();
    _timer.cancel();
    super.dispose();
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
                    "Confirming Deposit",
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
              60.sbH,
              Container(
                child: Column(
                  children: [
                    Text(
                      "Confirming Transaction $_countdown",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        color: AppColors.bgContrast,
                      ),
                    ),

                    16.sbH,

                    // METHOD 1: Bouncing Line
                    Container(
                      width: 329,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.accentColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: AnimatedBuilder(
                        animation: _slidingAnimation,
                        builder: (context, child) => Align(
                          alignment: Alignment(
                              _slidingAnimation.value * 2 - 1, 0), // -1 to 1
                          child: Container(
                            width: 60, // Width of the moving line
                            height: 3,
                            decoration: BoxDecoration(
                              color: AppColors.moderateBlue,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),

                    40.sbH,

                    // Description
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 42),
                      child: Text(
                        "We are confirming your transaction. You will get notified once payment is confirmed.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textLight,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
