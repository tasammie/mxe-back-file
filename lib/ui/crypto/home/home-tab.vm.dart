// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/model/res_model.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart'; // Add this import
// import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class CryptoHomeTabViewModel extends BaseViewModel {
//   final userApi = getIt<TransactionsApiService>();
//   final storageService = getIt<StorageService>(); // Add this

//   checkIndexCache() {
//     notifyListeners();
//   }

//   int selectedIndex = 1;

//   void onItemTapped(int index) {
//     selectedIndex = index;
//     if (index == 0) {
//       navigationService.navigateToReplace(Routes.homeRoute);
//     }
//     debugPrint("🔄 Selected index set to: $selectedIndex"); // Add this debug
//     notifyListeners();
//   }

//   // Rest of your existing code...
//   final TextEditingController airtime = TextEditingController();
//   final TextEditingController data = TextEditingController();

//   void refresh() {
//     notifyListeners();
//   }

//   getInflowAndOutFlow() async {
//     dropKeyboard();
//     startLoader();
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

// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/model/res_model.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart';
// import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class CryptoHomeTabViewModel extends BaseViewModel {
//   final userApi = getIt<TransactionsApiService>();
//   final storageService = getIt<StorageService>();

//   CryptoHomeTabViewModel() {
//     selectedIndex = 0; // Start with Finance tab
//     debugPrint("🚀 CryptoHomeTabViewModel: Constructor called");
//     checkIndexCache();
//   }

//   checkIndexCache() {
//     debugPrint("🚀 CryptoHomeTabViewModel: Checking index cache, selectedIndex = $selectedIndex");
//     notifyListeners();
//   }

//   int selectedIndex = 0;

//   void onItemTapped(int index) {
//     debugPrint("🚀 CryptoHomeTabViewModel: onItemTapped called with index: $index");

//     selectedIndex = index;

//     debugPrint("🚀 CryptoHomeTabViewModel: Selected index set to: $selectedIndex");
//     notifyListeners();
//   }

//   // Helper methods for wallet onboarding
//   Future<bool> hasSeenWalletOnboarding() async {
//     final result = await storageService.getBool('walletOnboardingComplete') ?? false;
//     debugPrint("🚀 CryptoHomeTabViewModel: hasSeenWalletOnboarding = $result");
//     return result;
//   }

//   Future<void> markWalletOnboardingComplete() async {
//     debugPrint("🚀 CryptoHomeTabViewModel: markWalletOnboardingComplete called");
//     await storageService.setBool('walletOnboardingComplete', true);
//   }

//   final TextEditingController airtime = TextEditingController();
//   final TextEditingController data = TextEditingController();

//   void refresh() {
//     debugPrint("🚀 CryptoHomeTabViewModel: refresh called");
//     notifyListeners();
//   }

//   getInflowAndOutFlow() async {
//     debugPrint("🚀 CryptoHomeTabViewModel: getInflowAndOutFlow called");
//     try {
//       ResModel res = await userApi.getInflowAndOutflow();
//       if (res.success ?? false) {
//         debugPrint("🚀 CryptoHomeTabViewModel: getInflowAndOutFlow success");
//         return;
//       } else {
//         debugPrint("🚀 CryptoHomeTabViewModel: getInflowAndOutFlow failed: ${res.message}");
//         showCustomToast(res.message!);
//       }
//     } catch (e) {
//       debugPrint("🚀 CryptoHomeTabViewModel: getInflowAndOutFlow error: $e");
//       showCustomToast("Failed to load data");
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

class CryptoHomeTabViewModel extends BaseViewModel {
  final userApi = getIt<TransactionsApiService>();
  final storageService = getIt<StorageService>();
  final navigationService = getIt<NavigationService>();

  // CryptoHomeTabViewModel() {
  //   selectedIndex = 0; // Start with Finance tab
  //   debugPrint("🚀 CryptoHomeTabViewModel: Constructor called");
  //   checkIndexCache();
  // }
  CryptoHomeTabViewModel() {
    selectedIndex = 1; // ✅ Start on Wallets tab (index 1)
    debugPrint("🚀 CryptoHomeTabViewModel: Constructor called");
    checkIndexCache();
  }

  checkIndexCache() {
    debugPrint(
        "🚀 CryptoHomeTabViewModel: Checking index cache, selectedIndex = $selectedIndex");
    notifyListeners();
  }

  int selectedIndex = 0;

  void onItemTapped(int index) {
    debugPrint(
        "🚀 CryptoHomeTabViewModel: onItemTapped called with index: $index");

    // If Finance tab (index 0) is clicked, navigate back to main app
    if (index == 0) {
      debugPrint(
          "🚀 CryptoHomeTabViewModel: Finance tab clicked - navigating back to main app");
      navigationService.navigateToReplace(Routes.homeRoute);
      return;
    }

    selectedIndex = index;
    debugPrint(
        "🚀 CryptoHomeTabViewModel: Selected index set to: $selectedIndex");
    notifyListeners();
  }

  // Helper methods for wallet onboarding
  Future<bool> hasSeenWalletOnboarding() async {
    final result =
        await storageService.getBool('walletOnboardingComplete') ?? false;
    debugPrint("🚀 CryptoHomeTabViewModel: hasSeenWalletOnboarding = $result");
    return result;
  }

  Future<void> markWalletOnboardingComplete() async {
    debugPrint(
        "🚀 CryptoHomeTabViewModel: markWalletOnboardingComplete called");
    await storageService.setBool('walletOnboardingComplete', true);
  }

  final TextEditingController airtime = TextEditingController();
  final TextEditingController data = TextEditingController();

  void refresh() {
    debugPrint("🚀 CryptoHomeTabViewModel: refresh called");
    notifyListeners();
  }

  getInflowAndOutFlow() async {
    debugPrint("🚀 CryptoHomeTabViewModel: getInflowAndOutFlow called");
    try {
      ResModel res = await userApi.getInflowAndOutflow();
      if (res.success ?? false) {
        debugPrint("🚀 CryptoHomeTabViewModel: getInflowAndOutFlow success");
        return;
      } else {
        debugPrint(
            "🚀 CryptoHomeTabViewModel: getInflowAndOutFlow failed: ${res.message}");
        showCustomToast(res.message!);
      }
    } catch (e) {
      debugPrint("🚀 CryptoHomeTabViewModel: getInflowAndOutFlow error: $e");
      showCustomToast("Failed to load data");
    }
  }
}
