// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
// import 'package:mxe_mobile/locator.dart';

// class TradeHomeViewModel extends BaseViewModel {
//   final userApi = getIt<TransactionsApiService>();
//   // CryptoHomeTabViewModel() {
//   //   checkIndexCache();
//   // }
//   checkIndexCache() {
//     // selectedIndex = appCache.cryptoHomePageIndex;
//     notifyListeners();
//   }

//   int selectedIndex = 1;

//   void onItemTapped(int index) {
//     selectedIndex = index;
//     notifyListeners();
//   }

//   // User user = User();
//   final TextEditingController airtime = TextEditingController();
//   final TextEditingController data = TextEditingController();

//   void refresh() {
//     // user = userService.userCredentials.value;
//     notifyListeners();
//   }
// }

import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
import 'package:mxe_mobile/locator.dart';

class TradeHomeViewModel extends BaseViewModel {
  final userApi = getIt<TransactionsApiService>();

  checkIndexCache() {
    selectedIndex = 0; // Change to 0
    notifyListeners();
  }

  int selectedIndex = 0; // Change from 1 to 0

  void onItemTapped(int index) {
    selectedIndex = 0; // Always 0 for single tab
    notifyListeners();
  }

  final TextEditingController airtime = TextEditingController();
  final TextEditingController data = TextEditingController();

  void refresh() {
    notifyListeners();
  }
}
