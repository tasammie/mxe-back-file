import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';

class CryptoHomeViewModel extends BaseViewModel {
  String? ref;
  String? id;

  int selectedIndex = 0;
  void onItemTapped(int index) {
    selectedIndex = index;
    notifyListeners();
  }


  int pageIndex = 0;

  updatePageIndex({int? index}) {
    pageIndex = index!;
    notifyListeners();
  }
}
