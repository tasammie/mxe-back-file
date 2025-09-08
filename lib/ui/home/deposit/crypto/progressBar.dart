
import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';

class ProgressStepIndicator extends StatelessWidget {
  final int currentStep; // 1, 2, or 3

  const ProgressStepIndicator({
    Key? key,
    required this.currentStep,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayStep = currentStep + 1;
    return Column(
      children: [
        // Progress Steps
        Row(
          children: [
            32.sbW,
            _buildStepIndicator(1, displayStep),
            // _buildStepIndicator(1, currentStep >= 1, currentStep > 1),
            Expanded(
              child: Divider(
                thickness: 2,
                color: currentStep > 1 ? AppColors.moderateBlue : null,
              ),
            ),
            _buildStepIndicator(2, displayStep),

            // _buildStepIndicator(2, currentStep >= 2, currentStep > 2),
            Expanded(
              child: Divider(
                thickness: 2,
                color: currentStep > 2 ? AppColors.moderateBlue : null,
              ),
            ),
            _buildStepIndicator(3, displayStep),

            // _buildStepIndicator(3, currentStep >= 3, currentStep > 3),
            32.sbW,
          ],
        ),
        8.sbH,
        Row(
          children: [
            Text(
              "Choose Asset",
              style: TextStyle(
                fontWeight:
                    currentStep == 1 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            Expanded(child: Container()),
            Text(
              "Send",
              style: TextStyle(
                fontWeight:
                    currentStep == 2 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            Expanded(child: Container()),
            Text(
              "Confirmation",
              style: TextStyle(
                fontWeight:
                    currentStep == 3 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStepIndicator(int stepNumber, int currentDisplayStep) {
    bool isCompleted = stepNumber < currentDisplayStep;
    bool isActive = stepNumber == currentDisplayStep;

    Color borderColor;
    Color fillColor;
    Widget icon;

    if (isCompleted) {
      borderColor = AppColors.moderateBlue;
      fillColor = AppColors.moderateBlue;
      icon = const Icon(Icons.check, color: Colors.white, size: 16);
    } else if (isActive) {
      borderColor = AppColors.moderateBlue;
      fillColor = Colors.white;
      icon = Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.moderateBlue,
        ),
      );
    } else {
      // Future step (no dot inside)
      borderColor = AppColors.grey;
      fillColor = Colors.white;
      icon = const SizedBox.shrink();
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fillColor,
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Center(child: icon),
    );
  }
}
