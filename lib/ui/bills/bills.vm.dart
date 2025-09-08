import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/utils/bills-utils.dart';

/// Simplified Bills ViewModel - Only handles navigation
class BillsViewModel extends BaseViewModel {
  
  void init() {
    // No complex initialization needed
    // Bills service handles all data loading
  }

  /// Navigate to appropriate service page based on bill type
  void navigateToServicePage(BuildContext context, BillsEnum type) {
    final route = getRouteFromIdentifier(type.identifier);
    
    if (route == null) {
      debugPrint('No route found for ${type.identifier}');
      return;
    }

    debugPrint('Navigating to $route for ${type.title}');
    navigationService.navigateTo(route);
  }
}
