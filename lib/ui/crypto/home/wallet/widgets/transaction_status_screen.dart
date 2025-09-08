import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';

class TransactionStatusScreen extends StatelessWidget {
  const TransactionStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Transaction Status")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Your account has been funded with:",
                style: AppTextStyle.headingHeading3),
            const Text("NGN 890,678.44", style: AppTextStyle.headingHeading2),
            32.sbH,
            UiButton(text: "Continue", onPressed: () => Navigator.pop(context)),
            12.sbH,
            TextButton(
                onPressed: () {},
                child: const Text("View Transaction Details")),
          ],
        ),
      ),
    );
  }
}
