import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_flow_vm.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_step_indicator.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';

class CompletionScreen extends StatelessWidget {
  final SwapViewModel viewModel;

  const CompletionScreen({Key? key, required this.viewModel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FourStepProgressIndicator(currentStep: 3),
          const SizedBox(height: 20),

          // Completion message
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Success icon
                Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset("success".svg)),
                const SizedBox(height: 24),

                // Success message
                const Text(
                  'Your account hasd been funded with:',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  NumberFormat.currency(
                    symbol: viewModel.toCurrency == 'NGN' ? 'NGN ' : '\$',
                    decimalDigits: 2,
                  ).format(viewModel.toAmount),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),

                // Buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Return to home screen
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      // primary: Colors.blue,
                      backgroundColor: AppColors.boldSemantic,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Continue',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    // Show transaction details
                    // This could navigate to a transaction details screen
                  },
                  child: const Text(
                    'View Transaction Details',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
