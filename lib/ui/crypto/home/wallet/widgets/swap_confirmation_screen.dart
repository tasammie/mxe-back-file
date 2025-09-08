import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';

class SwapConfirmationScreen extends StatelessWidget {
  const SwapConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Confirmation"),
          backgroundColor: Colors.white,
          elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("You will pay", style: AppTextStyle.labelMdBold),
            const Text("0.01 BTC", style: AppTextStyle.headingHeading2),
            const Text("NGN 890,678.44", style: AppTextStyle.headingHeading4),
            24.sbH,
            const Text("Transaction Details", style: AppTextStyle.labelMdBold),
            8.sbH,
            const Text("Estimated Time: 30 minutes",
                style: AppTextStyle.labelSmRegular),
            const Text("Rate: 1 BTC = 99,0090,382.383 NGN",
                style: AppTextStyle.labelSmRegular),
            const Text("Fee: NGN 15,102.12",
                style: AppTextStyle.labelSmRegular),
            const Spacer(),
            UiButton(
                text: "Continue",
                onPressed: () {
                  Navigator.pushNamed(context, Routes.qrConfirmation);
                })
          ],
        ),
      ),
    );
  }
}
