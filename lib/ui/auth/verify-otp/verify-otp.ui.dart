import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/styles.dart';

import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/ui/auth/verify-otp/verify-otp.vm.dart';
import 'package:mxe_mobile/utils/otp_timer_utils.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/square-btn.dart';
import 'package:otp_timer_button/otp_timer_button.dart';
import 'package:pinput/pinput.dart';
import 'package:smart_auth/smart_auth.dart';

bool resendOTP = false;

class VerifyOtp extends StatefulWidget {
  final String? route;
  const VerifyOtp({Key? key, this.route}) : super(key: key);

  @override
  State<VerifyOtp> createState() => _VerifyOtpState();
}

class _VerifyOtpState extends State<VerifyOtp> {
  OtpTimerButtonController controller = OtpTimerButtonController();
  final smartAuth = SmartAuth.instance;
  late final TextEditingController pinController;
  late final FocusNode focusNode;

  @override
  void initState() {
    super.initState();
    pinController = TextEditingController();
    focusNode = FocusNode();
    _startSmsListener();
  }

  @override
  void dispose() {
    smartAuth.removeSmsRetrieverApiListener();
    smartAuth.removeUserConsentApiListener();
    pinController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  Future<void> _startSmsListener() async {
    try {
      final res = await smartAuth.getSmsWithUserConsentApi();
      if (res.hasData) {
        debugPrint("OTP SMS received: ${res.data?.code}");
        pinController.text = res.requireData.code ?? "";
        pinController.selection = TextSelection.fromPosition(
          TextPosition(offset: pinController.text.length),
        );
      } else if (res.isCanceled) {
        debugPrint("User canceled SMS retrieval.");
      } else {
        debugPrint("Error receiving SMS: $res");
      }
    } catch (e) {
      debugPrint("Error starting SMS listener: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<OtpVerificationViewModel>(
        builder: (context, model, child) => Scaffold(
            appBar: customAppBar(
              "",
            ),
            resizeToAvoidBottomInset: true,
            extendBody: true,
            body: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  12.sbH,
                  Center(
                    child: IHeader(
                      centerAlign: true,
                      title: "Enter the Code",
                      subTitle:
                          "We have sent a code to ${model.authRepo.phone ?? ""} to approve this device",
                    ),
                  ),
                  36.sbH,

                  /// **OTP Input Using TextFormField**

                  Center(
                    child: Pinput(
                      key: const Key("otp-field"),

                      controller: pinController,
                      focusNode: focusNode,
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: focusedPinTheme,
                      submittedPinTheme: submittedPinTheme,
                      errorPinTheme: errorPinTheme,
                      pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                      keyboardType: TextInputType.number,
                      obscuringCharacter: "•",
                      obscureText: true,
                      showCursor: true,
                      length: 4,
                      onChanged: (value) {
                        model.setOtp(value);

                        // model.otp = value;
                        // if (model.otp!.length == 4) {
                        //   model.verifyOtp();
                        // }
                      },
                      onSubmitted: (value) => model.verifyOtp(widget.route),
                      //   onSubmitted:
                      //   (value) => model.verifyOtp(widget.route);
                      //   // model.otp = value;
                      //   // if (model.otp!.length == 4) {
                      //   //   model.verifyOtp();
                      //   // }
                      // },
                    ),
                  ),

                  50.sbH,

                  /// **Resend OTP Button**
                  Center(
                    child: OtpTimer(
                        duration: 120,
                        onPressed: resendOTP ? () => model.resendOtp() : () {}),
                  ),
                  100.sbH,

                  /// **Verify OTP Button**
                  Align(
                      alignment: Alignment.centerRight,
                      child: SquareButton(
                        isActive: model.hasOTP,
                        onClick: () => model.verifyOtp(widget.route),
                      )),
                ],
              ),
            )));
  }
}

class OtpTimer extends StatefulWidget {
  final int duration;
  final Function() onPressed;

  const OtpTimer({super.key, required this.duration, required this.onPressed});

  @override
  State<OtpTimer> createState() => _OtpTimerState();
}

class _OtpTimerState extends State<OtpTimer> {
  late int remainingTime;
  Timer? _timer;
  bool isCountingDown = true;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    remainingTime = widget.duration;
    setState(() {
      isCountingDown = true;
      resendOTP = false; // Disable resend during countdown
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingTime > 0) {
        setState(() {
          remainingTime--;
        });
      } else {
        timer.cancel();
        setState(() {
          isCountingDown = false;
          resendOTP = true; // Enable resend when timer ends
        });
      }
    });
  }

  // void startTimer() {
  //   remainingTime = widget.duration;
  //   _timer?.cancel(); // Cancel existing timer
  //   _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
  //     if (remainingTime > 0) {
  //       setState(() {
  //         remainingTime--;
  //       });
  //     } else {
  //       timer.cancel();
  //       setState(() {
  //         isCountingDown = false;
  //         resendOTP = true; // Enable "Resend OTP" button
  //       });
  //     }
  //   });
  // }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isCountingDown
          ? null
          : () {
              widget.onPressed();
              startTimer(); // This will set resendOTP = false automatically
            },
      // onTap: isCountingDown
      //     ? null
      //     : () {
      //         widget.onPressed();
      //         setState(() {
      //           isCountingDown = true;
      //           resendOTP = true; // Restart countdown
      //         });
      //         startTimer();
      //       },

      behavior: HitTestBehavior.opaque,
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textLight,
                ),
                children: [
                  TextSpan(
                    text: isCountingDown ? "Resend in " : '',
                    style: AppTextStyle.labelSmRegular,
                  ),
                  TextSpan(
                    text:
                        isCountingDown ? " ${remainingTime}s" : "Tap to Resend",
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: isCountingDown
                          ? AppColors.grey
                          : AppColors.moderateBlue,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
