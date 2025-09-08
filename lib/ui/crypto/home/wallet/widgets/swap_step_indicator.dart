
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';

class FourStepProgressIndicator extends StatelessWidget {
  final int currentStep; // Now expects 0, 1, 2, or 3

  const FourStepProgressIndicator({
    Key? key,
    required this.currentStep,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Convert 0-based to 1-based for display
    final displayStep = currentStep + 1;

    return Column(
      children: [
        // Progress Steps
        Row(
          children: [
            16.sbW,
            _buildStepIndicator(1, displayStep),
            Expanded(
              child: Divider(
                thickness: 2,
                color: displayStep > 1 ? AppColors.moderateBlue : null,
              ),
            ),
            _buildStepIndicator(2, displayStep),
            Expanded(
              child: Divider(
                thickness: 2,
                color: displayStep > 2 ? AppColors.moderateBlue : null,
              ),
            ),
            _buildStepIndicator(3, displayStep),
            Expanded(
              child: Divider(
                thickness: 2,
                color: displayStep > 3 ? AppColors.moderateBlue : null,
              ),
            ),
            _buildStepIndicator(4, displayStep),
            16.sbW,
          ],
        ),

        8.sbH,
        Row(
          children: [
            Expanded(
              child: Text(
                "Choose Asset",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight:
                      displayStep == 1 ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12.sp,
                ),
              ),
            ),
            Expanded(
              child: Text(
                "Withdrawal",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight:
                      displayStep == 2 ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12.sp,
                ),
              ),
            ),
            Expanded(
              child: Text(
                "Confirmation",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight:
                      displayStep == 3 ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12.sp,
                ),
              ),
            ),
            Expanded(
              child: Text(
                "Completion",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight:
                      displayStep == 4 ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12.sp,
                ),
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
