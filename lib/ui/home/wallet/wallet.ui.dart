// import 'package:flutter/material.dart';

// class WalletPage extends StatefulWidget {
//   const WalletPage({super.key});

//   @override
//   State<WalletPage> createState() => _WalletPageState();
// }

// class _WalletPageState extends State<WalletPage> {
//   @override
//   Widget build(BuildContext context) {
//     return const Placeholder();
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.ui.dart';
import 'package:mxe_mobile/ui/home/home-tab.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/locator.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => WalletPageState();
}

class WalletPageState extends State<WalletPage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool hasSeenOnboarding = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    checkOnboardingStatus();
  }

  Future<void> checkOnboardingStatus() async {
    debugPrint("🔍 WalletPage: Checking onboarding status...");
    
    final homeViewModel = getIt<HomeTabViewModel>();
    final seen = await homeViewModel.hasSeenWalletOnboarding();
    
    debugPrint("🔍 WalletPage: Has seen onboarding = $seen");
    
    if (mounted) {
      setState(() {
        hasSeenOnboarding = seen;
        isLoading = false;
      });
    }
  }

  Future<void> completeOnboarding() async {
    debugPrint("🔍 WalletPage: Completing onboarding...");
    
    final homeViewModel = getIt<HomeTabViewModel>();
    await homeViewModel.markWalletOnboardingComplete();
    
    if (mounted) {
      setState(() {
        hasSeenOnboarding = true;
      });
    }
    
    debugPrint("🔍 WalletPage: Onboarding completed!");
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    debugPrint("🔍 WalletPage: Building... isLoading=$isLoading, hasSeenOnboarding=$hasSeenOnboarding");
    
    // Show loading while checking onboarding status
    if (isLoading) {
      debugPrint("🔍 WalletPage: Showing loading indicator");
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    
    // Show onboarding if first time
    if (!hasSeenOnboarding) {
      debugPrint("🔍 WalletPage: Showing onboarding content");
      return buildOnboardingContent();
    }
    
    // Show main wallet content
    debugPrint("🔍 WalletPage: Showing main wallet content");
    return const CryptoWalletPage();
  }

  Widget buildOnboardingContent() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Simple icon instead of SVG
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.moderateBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet,
                size: 60,
                color: AppColors.moderateBlue,
              ),
            ),
            40.sbH,
            Text(
              "Welcome to Web3",
              style: AppTextStyle.bigBold.copyWith(color: AppColors.bgContrast),
              textAlign: TextAlign.center,
            ),
            16.sbH,
            Text(
              "Manage your crypto assets and explore decentralized finance",
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textLight,
              ),
              textAlign: TextAlign.center,
            ),
            40.sbH,
            UiButton(
              text: "Continue",
              onPressed: () {
                completeOnboarding();
              },
            ),
            20.sbH,
          ],
        ),
      ),
    );
  }
}