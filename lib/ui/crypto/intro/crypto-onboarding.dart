

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.ui.dart';
import 'package:mxe_mobile/ui/crypto/home/home-tab.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/locator.dart';

class CryptoWalletWrapper extends StatefulWidget {
  const CryptoWalletWrapper({super.key});

  @override
  State<CryptoWalletWrapper> createState() => CryptoWalletWrapperState();
}

class CryptoWalletWrapperState extends State<CryptoWalletWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool?
      hasSeenOnboarding; 
  late CryptoHomeTabViewModel homeViewModel;

  @override
  void initState() {
    super.initState();
    debugPrint(" CryptoWalletWrapper: initState called");
    homeViewModel = getIt<CryptoHomeTabViewModel>();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    debugPrint("CryptoWalletWrapper: Checking onboarding status...");

    try {
      final seen = await homeViewModel.hasSeenWalletOnboarding();

      debugPrint("CryptoWalletWrapper: Has seen onboarding = $seen");

      if (mounted) {
        setState(() {
          hasSeenOnboarding = seen;
        });
      }
    } catch (e) {
      debugPrint(" CryptoWalletWrapper: Error checking onboarding: $e");
      if (mounted) {
        setState(() {
          hasSeenOnboarding = false; // Default to showing onboarding
        });
      }
    }
  }

  Future<void> _completeOnboarding() async {
    debugPrint(" CryptoWalletWrapper: Completing onboarding...");

    try {
      await homeViewModel.markWalletOnboardingComplete();

      if (mounted) {
        setState(() {
          hasSeenOnboarding = true;
        });
      }

      debugPrint("CryptoWalletWrapper: Onboarding completed!");
    } catch (e) {
      debugPrint(" CryptoWalletWrapper: Error completing onboarding: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (hasSeenOnboarding == null) {
     
    }

    if (hasSeenOnboarding == false) {
      return _buildOnboardingContent();
    }

    // Show main wallet content
    return const CryptoWalletPage();
  }

  Widget _buildOnboardingContent() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SvgPicture.asset('crypto-intro'.svg),

            Text(
              "Welcome to Web3",
              style: AppTextStyle.bigBold.copyWith(color: AppColors.bgContrast),
            ),

            8.sbH,

            UiButton(
              text: "Continue",
              onPressed: () {
                debugPrint("🚀 CryptoWalletWrapper: Continue button pressed");
                _completeOnboarding();
              },
            ),

            8.sbH,

            Expanded(
              child: SvgPicture.asset(
                'crypto-animation'.svg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
