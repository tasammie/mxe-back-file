// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/core/styles/textstyles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/crypto/home/home-tab.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';

// class CryptoOnboarding extends StatefulWidget {
//   const CryptoOnboarding({super.key});

//   @override
//   createState() => CryptoOnboardingState();
// }

// class CryptoOnboardingState extends State<CryptoOnboarding> {
//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: false,
//       onPopInvoked: (didPop) {
//         if (!didPop) {
//           SystemNavigator.pop();
//         }
//       },
//       child: Scaffold(
//         body: BaseView<CryptoHomeTabViewModel>(
//           // body: BaseView<CryptoOnboardingViewModel>(
//           builder: (context, model, child) => SafeArea(
//             child: Container(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 children: [
//                   SvgPicture.asset('crypto-intro'.svg),
//                   Text(
//                     "Welcome to Web3",
//                     style: AppTextStyle.bigBold
//                         .copyWith(color: AppColors.bgContrast),
//                   ),
//                   8.sbH,
//                   UiButton(
//                     text: "Continue",
//                     onPressed: () =>
//                         Navigator.pushNamed(context, Routes.cryptoHome),
//                   ),
//                   8.sbH,
//                   // UiButton(
//                   // color: AppColors.white,
//                   // text: "I already have one",
//                   // textColor: AppColors.moderateBlue,
//                   // onPressed: () => haveWalletBottomSheet(context),
//                   // ),
//                   Expanded(
//                     child: SvgPicture.asset(
//                       'crypto-animation'.svg,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/core/styles/textstyles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/crypto/home/home-tab.vm.dart';
// import 'package:mxe_mobile/ui/home/home-tab.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/locator.dart';

// class CryptoOnboarding extends StatefulWidget {
//   const CryptoOnboarding({super.key});

//   @override
//   createState() => CryptoOnboardingState();
// }

// class CryptoOnboardingState extends State<CryptoOnboarding> {
//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: false,
//       onPopInvoked: (didPop) {
//         if (!didPop) {
//           SystemNavigator.pop();
//         }
//       },
//       child: Scaffold(
//         body: BaseView<CryptoHomeTabViewModel>(
//           builder: (context, model, child) => SafeArea(
//             child: Container(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 children: [
//                   SvgPicture.asset('crypto-intro'.svg),
//                   Text(
//                     "Welcome to Web3",
//                     style: AppTextStyle.bigBold
//                         .copyWith(color: AppColors.bgContrast),
//                   ),
//                   8.sbH,
//                   UiButton(
//                     text: "Continue",
//                     onPressed: () {
//                       // Mark onboarding as complete
//                       final homeViewModel = getIt<HomeTabViewModel>();
//                       homeViewModel.markWalletOnboardingComplete();

//                       // Navigate to wallet
//                       Navigator.pushNamed(context, Routes.cryptoHome);
//                     },
//                   ),
//                   8.sbH,
//                   Expanded(
//                     child: SvgPicture.asset(
//                       'crypto-animation'.svg,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/core/styles/textstyles.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.ui.dart';
// import 'package:mxe_mobile/ui/home/home-tab.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/locator.dart';

// class WalletPage extends StatefulWidget {
//   const WalletPage({super.key});

//   @override
//   State<WalletPage> createState() => WalletPageState();
// }

// class WalletPageState extends State<WalletPage> with AutomaticKeepAliveClientMixin {
//   @override
//   bool get wantKeepAlive => true;

//   bool hasSeenOnboarding = false;
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     checkOnboardingStatus();
//   }

//   Future<void> checkOnboardingStatus() async {
//     debugPrint("🔍 WalletPage: Checking onboarding status...");

//     final homeViewModel = getIt<HomeTabViewModel>();
//     final seen = await homeViewModel.hasSeenWalletOnboarding();

//     debugPrint("🔍 WalletPage: Has seen onboarding = $seen");

//     setState(() {
//       hasSeenOnboarding = seen;
//       isLoading = false;
//     });
//   }

//   Future<void> completeOnboarding() async {
//     final homeViewModel = getIt<HomeTabViewModel>();
//     await homeViewModel.markWalletOnboardingComplete();

//     setState(() {
//       hasSeenOnboarding = true;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     super.build(context);

//     debugPrint("🔍 WalletPage: Building... isLoading=$isLoading, hasSeenOnboarding=$hasSeenOnboarding");

//     // Show loading while checking onboarding status
//     if (isLoading) {
//       debugPrint("🔍 WalletPage: Showing loading indicator");
//       return const Center(
//         child: CircularProgressIndicator(),
//       );
//     }

//     // Show onboarding if first time
//     if (!hasSeenOnboarding) {
//       debugPrint("🔍 WalletPage: Showing onboarding content");
//       return buildOnboardingContent();
//     }

//     // Show main wallet content
//     debugPrint("🔍 WalletPage: Showing main wallet content");
//     return const CryptoWalletPage();
//   }

//   Widget buildOnboardingContent() {
//     return SafeArea(
//       child: Container(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // Simple icon instead of SVG
//             Container(
//               width: 120,
//               height: 120,
//               decoration: BoxDecoration(
//                 color: AppColors.moderateBlue.withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.account_balance_wallet,
//                 size: 60,
//                 color: AppColors.moderateBlue,
//               ),
//             ),
//             40.sbH,
//             Text(
//               "Welcome to Web3",
//               style: AppTextStyle.bigBold.copyWith(color: AppColors.bgContrast),
//               textAlign: TextAlign.center,
//             ),
//             16.sbH,
//             Text(
//               "Manage your crypto assets and explore decentralized finance",
//               style: TextStyle(
//                 fontSize: 16,
//                 color: AppColors.textLight,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             40.sbH,
//             UiButton(
//               text: "Continue",
//               onPressed: () {
//                 completeOnboarding();
//               },
//             ),
//             20.sbH,
//           ],
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/core/styles/textstyles.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.ui.dart';
// import 'package:mxe_mobile/ui/crypto/home/home-tab.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/locator.dart';

// class CryptoWalletWrapper extends StatefulWidget {
//   const CryptoWalletWrapper({super.key});

//   @override
//   State<CryptoWalletWrapper> createState() => CryptoWalletWrapperState();
// }

// class CryptoWalletWrapperState extends State<CryptoWalletWrapper>
//     with AutomaticKeepAliveClientMixin {
//   @override
//   bool get wantKeepAlive => true;

//   bool hasSeenOnboarding = false;
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     debugPrint("🚀 CryptoWalletWrapper: initState called");
//     checkOnboardingStatus();
//   }

//   Future<void> checkOnboardingStatus() async {
//     debugPrint("🚀 CryptoWalletWrapper: Checking onboarding status...");

//     try {
//       final homeViewModel = getIt<CryptoHomeTabViewModel>();
//       final seen = await homeViewModel.hasSeenWalletOnboarding();

//       debugPrint("🚀 CryptoWalletWrapper: Has seen onboarding = $seen");

//       if (mounted) {
//         setState(() {
//           hasSeenOnboarding = seen;
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       debugPrint("🚀 CryptoWalletWrapper: Error checking onboarding: $e");
//       if (mounted) {
//         setState(() {
//           hasSeenOnboarding = false; // Default to showing onboarding
//           isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> completeOnboarding() async {
//     debugPrint("🚀 CryptoWalletWrapper: Completing onboarding...");

//     try {
//       final homeViewModel = getIt<CryptoHomeTabViewModel>();
//       await homeViewModel.markWalletOnboardingComplete();

//       if (mounted) {
//         setState(() {
//           hasSeenOnboarding = true;
//         });
//       }

//       debugPrint("🚀 CryptoWalletWrapper: Onboarding completed!");
//     } catch (e) {
//       debugPrint("🚀 CryptoWalletWrapper: Error completing onboarding: $e");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     super.build(context);

//     debugPrint(
//         "🚀 CryptoWalletWrapper: Building... isLoading=$isLoading, hasSeenOnboarding=$hasSeenOnboarding");

//     // Show loading while checking onboarding status
//     // if (isLoading) {
//     //   debugPrint("🚀 CryptoWalletWrapper: Showing loading indicator");
//     //   return const Center(
//     //     child: CircularProgressIndicator(),
//     //   );
//     // }

//     // Show onboarding if first time
//     if (!hasSeenOnboarding) {
//       debugPrint("🚀 CryptoWalletWrapper: Showing onboarding content");
//       return buildOnboardingContent();
//     }

//     // Show main wallet content
//     debugPrint("🚀 CryptoWalletWrapper: Showing main wallet content");
//     return const CryptoWalletPage();
//   }

//   Widget buildOnboardingContent() {
//     return SafeArea(
//       child: Container(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // Simple icon instead of SVG
//             Container(
//               width: 120,
//               height: 120,
//               decoration: BoxDecoration(
//                 color: AppColors.moderateBlue.withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.account_balance_wallet,
//                 size: 60,
//                 color: AppColors.moderateBlue,
//               ),
//             ),
//             40.sbH,
//             Text(
//               "Welcome to Web3",
//               style: AppTextStyle.bigBold.copyWith(color: AppColors.bgContrast),
//               textAlign: TextAlign.center,
//             ),
//             16.sbH,
//             Text(
//               "Manage your crypto assets and explore decentralized finance",
//               style: TextStyle(
//                 fontSize: 16,
//                 color: AppColors.textLight,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             40.sbH,
//             UiButton(
//               text: "Continue",
//               onPressed: () {
//                 debugPrint("🚀 CryptoWalletWrapper: Continue button pressed");
//                 completeOnboarding();
//               },
//             ),
//             20.sbH,
//           ],
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/core/styles/textstyles.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.ui.dart';
// import 'package:mxe_mobile/ui/crypto/home/home-tab.vm.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/locator.dart';

// class CryptoWalletWrapper extends StatefulWidget {
//   const CryptoWalletWrapper({super.key});

//   @override
//   State<CryptoWalletWrapper> createState() => CryptoWalletWrapperState();
// }

// class CryptoWalletWrapperState extends State<CryptoWalletWrapper>
//     with AutomaticKeepAliveClientMixin {
//   @override
//   bool get wantKeepAlive => true;

//   bool hasSeenOnboarding = false;
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     debugPrint("🚀 CryptoWalletWrapper: initState called");
//     checkOnboardingStatus();
//   }

//   Future<void> checkOnboardingStatus() async {
//     debugPrint("🚀 CryptoWalletWrapper: Checking onboarding status...");

//     try {
//       final homeViewModel = getIt<CryptoHomeTabViewModel>();
//       final seen = await homeViewModel.hasSeenWalletOnboarding();

//       debugPrint("🚀 CryptoWalletWrapper: Has seen onboarding = $seen");

//       if (mounted) {
//         setState(() {
//           hasSeenOnboarding = seen;
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       debugPrint("🚀 CryptoWalletWrapper: Error checking onboarding: $e");
//       if (mounted) {
//         setState(() {
//           hasSeenOnboarding = false; // Default to showing onboarding
//           isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> completeOnboarding() async {
//     debugPrint("🚀 CryptoWalletWrapper: Completing onboarding...");

//     try {
//       final homeViewModel = getIt<CryptoHomeTabViewModel>();
//       await homeViewModel.markWalletOnboardingComplete();

//       if (mounted) {
//         setState(() {
//           hasSeenOnboarding = true;
//         });
//       }

//       debugPrint("🚀 CryptoWalletWrapper: Onboarding completed!");
//     } catch (e) {
//       debugPrint("🚀 CryptoWalletWrapper: Error completing onboarding: $e");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     super.build(context);

//     debugPrint(
//         "🚀 CryptoWalletWrapper: Building... isLoading=$isLoading, hasSeenOnboarding=$hasSeenOnboarding");

//     // Show loading while checking onboarding status
//     if (isLoading) {
//       debugPrint("🚀 CryptoWalletWrapper: Showing loading indicator");
//       return const Center(
//         child: CircularProgressIndicator(),
//       );
//     }

//     // Show onboarding if first time
//     if (!hasSeenOnboarding) {
//       debugPrint("🚀 CryptoWalletWrapper: Showing onboarding content");
//       return buildOnboardingContent();
//     }

//     // Show main wallet content
//     debugPrint("🚀 CryptoWalletWrapper: Showing main wallet content");
//     return const CryptoWalletPage();
//   }

//   Widget buildOnboardingContent() {
//     return SafeArea(
//       child: Container(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             // ✅ PROPER FIGMA DESIGN - Use crypto-intro SVG like the original
//             SvgPicture.asset('crypto-intro'.svg),

//             // ✅ PROPER FIGMA DESIGN - Simple title
//             Text(
//               "Welcome to Web3",
//               style: AppTextStyle.bigBold.copyWith(color: AppColors.bgContrast),
//             ),

//             8.sbH,

//             // ✅ PROPER FIGMA DESIGN - Simple continue button
//             UiButton(
//               text: "Continue",
//               onPressed: () {
//                 debugPrint("🚀 CryptoWalletWrapper: Continue button pressed");
//                 completeOnboarding();
//               },
//             ),

//             8.sbH,

//             // ✅ PROPER FIGMA DESIGN - Animation at bottom
//             Expanded(
//               child: SvgPicture.asset(
//                 'crypto-animation'.svg,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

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
      hasSeenOnboarding; // ✅ Use nullable bool to distinguish between loading and false
  late CryptoHomeTabViewModel homeViewModel;

  @override
  void initState() {
    super.initState();
    debugPrint("🚀 CryptoWalletWrapper: initState called");
    homeViewModel = getIt<CryptoHomeTabViewModel>();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    debugPrint("🚀 CryptoWalletWrapper: Checking onboarding status...");

    try {
      // ✅ IMPROVED: Check synchronously first if possible
      final seen = await homeViewModel.hasSeenWalletOnboarding();

      debugPrint("🚀 CryptoWalletWrapper: Has seen onboarding = $seen");

      if (mounted) {
        setState(() {
          hasSeenOnboarding = seen;
        });
      }
    } catch (e) {
      debugPrint("🚀 CryptoWalletWrapper: Error checking onboarding: $e");
      if (mounted) {
        setState(() {
          hasSeenOnboarding = false; // Default to showing onboarding
        });
      }
    }
  }

  Future<void> _completeOnboarding() async {
    debugPrint("🚀 CryptoWalletWrapper: Completing onboarding...");

    try {
      await homeViewModel.markWalletOnboardingComplete();

      if (mounted) {
        setState(() {
          hasSeenOnboarding = true;
        });
      }

      debugPrint("🚀 CryptoWalletWrapper: Onboarding completed!");
    } catch (e) {
      debugPrint("🚀 CryptoWalletWrapper: Error completing onboarding: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // ✅ IMPROVED: Show loading only when hasSeenOnboarding is null (truly unknown)
    if (hasSeenOnboarding == null) {
      debugPrint("🚀 CryptoWalletWrapper: Still checking onboarding status...");
      // return const Center(
      //   child: CircularProgressIndicator(),
      // );
    }

    // ✅ IMPROVED: Clear decision - show onboarding or wallet content
    if (hasSeenOnboarding == false) {
      debugPrint("🚀 CryptoWalletWrapper: Showing onboarding content");
      return _buildOnboardingContent();
    }

    // Show main wallet content
    debugPrint("🚀 CryptoWalletWrapper: Showing main wallet content");
    return const CryptoWalletPage();
  }

  Widget _buildOnboardingContent() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ✅ PROPER FIGMA DESIGN - Use crypto-intro SVG
            SvgPicture.asset('crypto-intro'.svg),

            // ✅ PROPER FIGMA DESIGN - Simple title
            Text(
              "Welcome to Web3",
              style: AppTextStyle.bigBold.copyWith(color: AppColors.bgContrast),
            ),

            8.sbH,

            // ✅ PROPER FIGMA DESIGN - Simple continue button
            UiButton(
              text: "Continue",
              onPressed: () {
                debugPrint("🚀 CryptoWalletWrapper: Continue button pressed");
                _completeOnboarding();
              },
            ),

            8.sbH,

            // ✅ PROPER FIGMA DESIGN - Animation at bottom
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
