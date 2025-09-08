

// import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/enum/status-enum.dart';
import 'package:mxe_mobile/core/model/notification-reponse.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import 'package:mxe_mobile/widgets/transaction-pin/bills-pin.dart';
import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

class NotificationsViewModel extends BaseViewModel {
  ValueNotifier<List<NotificationModel>> notifications = ValueNotifier([]);
  final userApi = getIt<UserApiService>();
  final transactionApi = getIt<TransactionsApiService>();
  ValueNotifier<InsightsTimeLineEnum> timeline =
      ValueNotifier(InsightsTimeLineEnum.sevenDays);

  // Store pending request details for PIN flow
  NotificationModel? _pendingNotification;
  String? _pendingResponse;

  getNotifications() async {
    dropKeyboard();
    startLoader();
    try {
      // Get regular notifications
      NotificationResponse regularRes = await userApi.getNotifications();
      // Get fund request notifications
      NotificationResponse requestRes =
          await userApi.getNotifications(transactionType: "Request");

      debugPrint("🔔 Regular notifications: ${regularRes.data?.length ?? 0}");
      debugPrint("🔔 Request notifications: ${requestRes.data?.length ?? 0}");

      if ((regularRes.success ?? false) || (requestRes.success ?? false)) {
        stopLoader();
        // Combine both types of notifications
        List<NotificationModel> allNotifications = [];
        if (regularRes.data != null) allNotifications.addAll(regularRes.data!);
        if (requestRes.data != null) allNotifications.addAll(requestRes.data!);
        notifications.value = allNotifications;

        final allTypes =
            notifications.value.map((n) => n.transactionType).toSet();
        debugPrint("🔔 All unique transaction types: $allTypes");
        return;
      } else {
        stopLoader();
        showCustomToast("Failed to load notifications");
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  // Accept fund request with PIN flow
  acceptFundRequest(
      BuildContext context, NotificationModel notification) async {
    debugPrint(
        "🎯 ACCEPT: Starting accept request for ID: ${notification.sId}");
    _showPinBottomSheet(context, notification, 'accept');
  }

  // Decline fund request with PIN flow
  declineFundRequest(
      BuildContext context, NotificationModel notification) async {
    debugPrint(
        "🎯 DECLINE: Starting decline request for ID: ${notification.sId}");
    _showPinBottomSheet(context, notification, 'decline');
  }

  // Show PIN bottom sheet like in RequestViewModel
  _showPinBottomSheet(
      BuildContext context, NotificationModel notification, String response) {
    _pendingNotification = notification;
    _pendingResponse = response;

    showNewTransferPinBottomSheet(
      context,
      onCompleted: (pin) => userService.transactionPin = pin,
      onDone: () => _respondToFundRequest(notification, response),
    );
  }

  // ADD THIS NEW METHOD: Find matching fund request ID
  Future<String?> _getFundRequestId(NotificationModel notification) async {
    try {
      debugPrint(
          "🔍 Finding fund request ID for notification: ${notification.sId}");
      debugPrint("🔍 Notification amount: ${notification.amount}");

      ResModel res = await transactionApi.requestFundsHistory();

      if (res.success ?? false && res.data != null) {
        List<dynamic> requests = res.data;
        debugPrint("🔍 Found ${requests.length} fund requests");

        String? userId = await getIt<AuthenticationRepository>().getUserId();

        // FIXED: Look for requests where YOU are the SENDER (can accept/decline)
        for (var request in requests) {
          if (request['amount'] == notification.amount &&
              request['status'] == 'PENDING' &&
              request['senderId'] == userId) {
            // ← CHANGED: senderId instead of receiverId

            debugPrint("✅ Matched request ID: ${request['_id']}");
            return request['_id'];
          }
        }

        debugPrint("❌ No matching fund request found");
        return null;
      }

      return null;
    } catch (e) {
      debugPrint("💥 Error finding fund request ID: $e");
      return null;
    }
  }

  // UPDATED: API call to respond to fund request
  _respondToFundRequest(NotificationModel notification, String response) async {
    debugPrint("🔄 API CALL: Responding to fund request...");
    debugPrint("🔄 Notification ID: ${notification.sId}");
    debugPrint("🔄 Response: $response");

    dropKeyboard();
    startLoader();

    try {
      // Get the actual fund request ID
      String? fundRequestId = await _getFundRequestId(notification);

      if (fundRequestId == null) {
        stopLoader();
        showCustomToast('Could not find matching fund request');
        return;
      }

      debugPrint("🌐 Making API call with fund request ID: $fundRequestId");

      ResModel result = await userApi.respondToFundRequest(
        requestId: fundRequestId, // Use the correct fund request ID
        response: response,
      );

      debugPrint("✅ API Response received:");
      debugPrint("✅ Success: ${result.success}");
      debugPrint("✅ Message: ${result.message}");
      debugPrint("✅ Status Code: ${result.statusCode}");
      debugPrint("✅ Data: ${result.data}");

      bool isSuccess = result.success == true ||
          result.message?.contains("completed") == true ||
          result.message?.contains("declined") == true;

      if (isSuccess) {
        stopLoader();
        debugPrint("🎉 SUCCESS: Request ${response}ed successfully!");

        // Navigate to success page
        navigationService.navigateToReplace(
          Routes.transactionSuccessPageRoute,
          argument: SuccessData(
            amount: 'NGN ${notification.amount?.toString() ?? "0"}',
            rawAmount: notification.amount?.toString() ?? "0",
            title:
                "Request ${response == 'accept' ? 'Accepted' : 'Declined'} Successfully",
            transType:
                "Fund Request ${response == 'accept' ? 'Acceptance' : 'Decline'}",
            recipient: _extractSenderFromMessage(notification.message),
            subTitle: "You have successfully ${response}ed the fund request",
          ),
        );

        // Refresh notifications in the background
        debugPrint("🔄 Refreshing notifications...");
        await getNotifications();
      } else {
        stopLoader();
        debugPrint("❌ FAILED: ${result.message}");
        showCustomToast(result.message ?? 'Failed to $response request');
      }
    } catch (e) {
      debugPrint("💥 EXCEPTION: $e");
      stopLoader();
      showCustomToast('Error: ${e.toString()}');
    }
  }

  // Extract sender username from notification message
  String _extractSenderFromMessage(String? message) {
    if (message == null) return "";

    // Extract @username from message like "Fund Request from @John6002323 to @Temi0632629"
    final regex = RegExp(r'from (@\w+)');
    final match = regex.firstMatch(message);
    return match?.group(1) ?? "";
  }
}
