
import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/model/notification-reponse.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class CryptoNotificationsViewModel extends BaseViewModel {
  ValueNotifier<List<NotificationModel>> cryptoNotifications =
      ValueNotifier([]);
  final userApi = getIt<UserApiService>();

  getCryptoNotifications() async {
    dropKeyboard();
    startLoader();

    try {
      NotificationResponse response = await userApi.getNotifications();

      if (response.success ?? false) {
        stopLoader();

        // Filter for crypto-only notifications
        List<NotificationModel> allNotifications = response.data ?? [];
        List<NotificationModel> cryptoOnly =
            allNotifications.where((notification) {
          return isCryptoType(notification.transactionType);
        }).toList();

        cryptoNotifications.value = cryptoOnly;
        debugPrint("🟡 Found ${cryptoOnly.length} crypto notifications");
      } else {
        stopLoader();
        showCustomToast("Failed to load crypto notifications");
      }
    } catch (e) {
      debugPrint("Error loading crypto notifications: $e");
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  bool isCryptoType(String? transactionType) {
    if (transactionType == null) return false;

    String type = transactionType.toLowerCase();

    // Debug: Print all transaction types to see what we're getting
    debugPrint("🔍 Transaction type: $transactionType");

    return type == 'crypto';
  }
}
