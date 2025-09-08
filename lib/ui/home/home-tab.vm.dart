// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/model/res_model.dart';
// import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class HomeTabViewModel extends BaseViewModel {
//   final userApi = getIt<TransactionsApiService>();
//   HomeTabViewModel() {
//     checkIndexCache();
//   }
//   checkIndexCache() {
//     selectedIndex = appCache.homePageIndex;
//     notifyListeners();
//   }

//   late int selectedIndex;

//   void onItemTapped(int index) {
//     selectedIndex = index;
//     appCache.homePageIndex = index;
//     if (index == 1) {
//       appCache.homePageIndex = 0;
//       navigationService.navigateTo(Routes.cryptoOnboarding);
//     }
//     notifyListeners();
//   }

//   // User user = User();
//   final TextEditingController airtime = TextEditingController();
//   final TextEditingController data = TextEditingController();

//   void refresh() {
//     // user = userService.userCredentials.value;
//     notifyListeners();
//   }

//   getInflowAndOutFlow() async {
//     // dropKeyboard();
//     // startLoader();

//     try {
//       ResModel res = await userApi.getInflowAndOutflow();
//       if (res.success ?? false) {
//         stopLoader();

//         return;
//       } else {
//         //update viewState
//         stopLoader();
//         //show error message if any
//         showCustomToast(res.message!);
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       //show error message if any
//       showCustomToast(genericErrorMessage);
//     }
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/model/res_model.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class HomeTabViewModel extends BaseViewModel {
//   final userApi = getIt<TransactionsApiService>();
//   final storageService = getIt<StorageService>();

//   HomeTabViewModel() {
//     checkIndexCache();
//   }

//   checkIndexCache() {
//     selectedIndex = appCache.homePageIndex;
//     notifyListeners();
//   }

//   late int selectedIndex;

//   void onItemTapped(int index) async {
//     selectedIndex = index;
//     appCache.homePageIndex = index;

//     if (index == 1) {
//       // Check if user has seen wallet onboarding before
//       if (await hasSeenWalletOnboarding()) {
//         // Go directly to wallet page
//         navigationService.navigateTo(Routes.cryptoHome);
//       } else {
//         // Show onboarding for first time
//         appCache.homePageIndex = 0;
//         navigationService.navigateTo(Routes.cryptoOnboarding);
//       }
//     }
//     notifyListeners();
//   }

//   // Simple helper methods for onboarding state
//   Future<bool> hasSeenWalletOnboarding() async {
//     return await storageService.getBool('walletOnboardingComplete') ?? false;
//   }

//   Future<void> markWalletOnboardingComplete() async {
//     await storageService.setBool('walletOnboardingComplete', true);
//   }

//   // User user = User();
//   final TextEditingController airtime = TextEditingController();
//   final TextEditingController data = TextEditingController();

//   void refresh() {
//     // user = userService.userCredentials.value;
//     notifyListeners();
//   }

//   getInflowAndOutFlow() async {
//     try {
//       debugPrint("🔄 Starting getInflowAndOutFlow...");
//       ResModel res = await userApi.getInflowAndOutflow();
//       if (res.success ?? false) {
//         debugPrint("✅ getInflowAndOutFlow succeeded");
//         stopLoader();
//         return;
//       } else {
//         debugPrint("❌ getInflowAndOutFlow failed: ${res.message}");
//         stopLoader();
//         showCustomToast(res.message!);
//       }
//     } catch (e) {
//       debugPrint("❌ getInflowAndOutFlow exception: $e");
//       stopLoader();
//       showCustomToast(genericErrorMessage);
//     }
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/model/res_model.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class HomeTabViewModel extends BaseViewModel {
//   final userApi = getIt<TransactionsApiService>();
//   final storageService = getIt<StorageService>();

//   HomeTabViewModel() {
//     checkIndexCache();
//   }

//   checkIndexCache() {
//     selectedIndex = appCache.homePageIndex;
//     notifyListeners();
//   }

//   late int selectedIndex;

//   // SIMPLIFIED: Just handle tab switching, no navigation
//   void onItemTapped(int index) async {
//     selectedIndex = index;
//     appCache.homePageIndex = index;
//     notifyListeners();
//   }

//   // Helper methods for wallet onboarding (used by WalletPage)
//   Future<bool> hasSeenWalletOnboarding() async {
//     return await storageService.getBool('walletOnboardingComplete') ?? false;
//   }

//   Future<void> markWalletOnboardingComplete() async {
//     await storageService.setBool('walletOnboardingComplete', true);
//   }

//   final TextEditingController airtime = TextEditingController();
//   final TextEditingController data = TextEditingController();

//   void refresh() {
//     notifyListeners();
//   }

//   getInflowAndOutFlow() async {
//     try {
//       ResModel res = await userApi.getInflowAndOutflow();
//       if (res.success ?? false) {
//         stopLoader();
//         return;
//       } else {
//         stopLoader();
//         showCustomToast(res.message!);
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       showCustomToast(genericErrorMessage);
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
import 'package:mxe_mobile/core/services/navigation_service.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class HomeTabViewModel extends BaseViewModel {
  final userApi = getIt<TransactionsApiService>();
  final storageService = getIt<StorageService>();
  final navigationService = getIt<NavigationService>();

  HomeTabViewModel() {
    checkIndexCache();
  }

  checkIndexCache() {
    selectedIndex = appCache.homePageIndex;
    notifyListeners();
  }

  late int selectedIndex;

  // Navigate to crypto app when wallet tab is clicked
  void onItemTapped(int index) async {
    if (index == 1) {
      // Wallet tab clicked
      debugPrint("🔍 HomeTabViewModel: Navigating to crypto app");
      // Navigate to crypto app instead of just switching tabs
      navigationService.navigateToReplace(Routes.cryptoHome);
      return;
    }

    selectedIndex = index;
    appCache.homePageIndex = index;
    notifyListeners();
  }

  // Helper methods for wallet onboarding (used by WalletPage)
  Future<bool> hasSeenWalletOnboarding() async {
    return await storageService.getBool('walletOnboardingComplete') ?? false;
  }

  Future<void> markWalletOnboardingComplete() async {
    await storageService.setBool('walletOnboardingComplete', true);
  }

  final TextEditingController airtime = TextEditingController();
  final TextEditingController data = TextEditingController();

  void refresh() {
    notifyListeners();
  }

  getInflowAndOutFlow() async {
    try {
      ResModel res = await userApi.getInflowAndOutflow();
      if (res.success ?? false) {
        stopLoader();
        return;
      } else {
        stopLoader();
        showCustomToast(res.message!);
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }
}
