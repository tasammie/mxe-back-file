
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
