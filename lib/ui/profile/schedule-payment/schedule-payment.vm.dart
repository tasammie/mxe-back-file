
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/enum/eSchedule.dart';
import 'package:mxe_mobile/core/model/request/schedule_payment.dart';
import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class SchedulePaymentViewModel extends BaseViewModel {
  final transactionsApi = getIt<TransactionsApiService>();

  // State management with descriptive naming
  final ValueNotifier<List<ScheduledPayment>> userSchedules = ValueNotifier([]);
  final ValueNotifier<bool> loadingUserSchedules = ValueNotifier(false);
  final ValueNotifier<ScheduledPayment?> selectedSchedule = ValueNotifier(null);
  final ValueNotifier<List<RecentPayment>> paymentHistory = ValueNotifier([]);
  final ValueNotifier<bool> loadingScheduleData = ValueNotifier(false);
  final ValueNotifier<bool> hasReminder = ValueNotifier(false);
  final ValueNotifier<EScheduleType?> paymentFrequency = ValueNotifier(null);

  // Read-only access to prevent external modifications
  ValueListenable<List<ScheduledPayment>> get scheduledPayments => userSchedules;
  ValueListenable<bool> get isLoadingSchedules => loadingUserSchedules;
  ValueListenable<ScheduledPayment?> get currentSchedule => selectedSchedule;
  ValueListenable<List<RecentPayment>> get recentPayments => paymentHistory;
  ValueListenable<bool> get isLoadingDetails => loadingScheduleData;
  ValueListenable<bool> get reminderEnabled => hasReminder;
  ValueListenable<EScheduleType?> get scheduleType => paymentFrequency;

  // Caching to improve performance
  String? lastUserId;
  DateTime? lastDataFetch;
  static const Duration cacheLifetime = Duration(minutes: 5);

  // =============================================================================
  // User Schedule Management
  // =============================================================================

  Future<void> fetchUserScheduledPayments({bool refreshData = false}) async {
    final userId = userService.userCredentials.value.id;
    
    if (userId?.isEmpty != false) {
      showErrorMessage("User not authenticated");
      return;
    }

    if (!refreshData && shouldUseCachedData(userId!)) {
      return;
    }

    if (loadingUserSchedules.value) {
      return;
    }

    updateLoadingState(true);
    
    try {

      final response = await transactionsApi.getUserScheduledPayments(userId ?? '');

      if (!isResponseValid(response)) {
        handleBadResponse(response);
        return;
      }

      final serverData = response.data;
      if (serverData is! List) {
        showErrorMessage("Invalid server response format");
        return;
      }

      final parsedPayments = <ScheduledPayment>[];
      for (final item in serverData) {
        try {
          parsedPayments.add(ScheduledPayment.fromJson(item));
        } catch (e) {
          // Continue processing other items instead of failing completely
        }
      }

      userSchedules.value = parsedPayments;
      updateCacheInfo(userId ?? '');
      

    } catch (e, stackTrace) {
      debugPrint("❌ Exception fetching scheduled payments: $e");
      debugPrint("Stack trace: $stackTrace");
      showErrorMessage("Failed to load scheduled payments");
    } finally {
      updateLoadingState(false);
    }
  }

  // =============================================================================
  // Schedule Details Management
  // =============================================================================

  Future<void> fetchScheduleDetails(String scheduleId) async {
    if (scheduleId.isEmpty) {
      showErrorMessage("Invalid schedule ID");
      return;
    }

    if (loadingScheduleData.value) {
      return;
    }

    updateDetailsLoadingState(true);
    
    try {

      final cachedSchedule = findScheduleInMemory(scheduleId);
      if (cachedSchedule != null) {
        setActiveSchedule(cachedSchedule);
        return;
      }

      final response = await transactionsApi.getScheduleDetailsById(scheduleId);

      if (!isResponseValid(response)) {
        handleBadResponse(response);
        return;
      }

      final scheduleData = response.data;
      if (scheduleData == null) {
        showErrorMessage("Schedule not found");
        return;
      }

      final schedule = ScheduledPayment.fromJson(scheduleData);
      setActiveSchedule(schedule);

      parseRecentPayments(scheduleData);


    } catch (e, stackTrace) {
      debugPrint("❌ Exception fetching schedule details: $e");
      debugPrint("Stack trace: $stackTrace");
      showErrorMessage("Failed to load schedule details");
    } finally {
      updateDetailsLoadingState(false);
    }
  }

  Future<bool> stopScheduledPayment(String scheduleId, {String? reason}) async {
    if (scheduleId.isEmpty) {
      debugPrint("❌ Invalid schedule ID for stopping");
      showCustomToast("Invalid schedule ID");
      return false;
    }

    try {

      final response = await transactionsApi.stopScheduledPayment(
        scheduleId,
        reason: reason ?? "User requested cancellation"
      );

      if (isResponseValid(response)) {
        showCustomToast("Scheduled payment stopped successfully", success: true);

        removeScheduleFromMemory(scheduleId);
        fetchUserScheduledPayments(refreshData: true);
        
        return true;
      } else {
        final errorMessage = response.message ?? "Failed to stop scheduled payment";
        debugPrint("❌ Failed to stop schedule: $errorMessage");
        showCustomToast(errorMessage);
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Exception stopping schedule: $e");
      debugPrint("Stack trace: $stackTrace");
      showCustomToast("Error stopping scheduled payment");
      return false;
    }
  }

  Future<void> updateReminderSettings(String scheduleId, bool enabled) async {
    if (scheduleId.isEmpty) {
      return;
    }

    final previousState = hasReminder.value;
    
    try {
      // Update UI immediately for better user experience
      hasReminder.value = enabled;
      notifyListeners();


      final response = await transactionsApi.updateReminderSettings(scheduleId, enabled);

      if (isResponseValid(response)) {
        showCustomToast("Reminder ${enabled ? 'enabled' : 'disabled'}", success: true);
        
        // if (selectedSchedule.value != null) {
        //   selectedSchedule.value = selectedSchedule.value!.copyWith(
        //     reminderEnabled: enabled
        //   );
        // }
      } else {
        // Revert change if request failed
        hasReminder.value = previousState;
        debugPrint("❌ Failed to update reminder: ${response.message}");
        showCustomToast("Failed to update reminder settings");
      }
    } catch (e, stackTrace) {
      // Revert change if exception occurred
      hasReminder.value = previousState;
      debugPrint("❌ Exception updating reminder: $e");
      debugPrint("Stack trace: $stackTrace");
      showCustomToast("Error updating reminder settings");
    } finally {
      notifyListeners();
    }
  }

  // =============================================================================
  // Schedule Creation
  // =============================================================================

  Future<bool> createSchedule(Map<String, dynamic> scheduleData) async {
    if (!validateScheduleInput(scheduleData)) {
      return false;
    }

    try {
      debugPrint("🔄 Creating new scheduled payment...");

      final response = await transactionsApi.createSchedulePayment(
        scheduleData: scheduleData
      );

      if (isResponseValid(response)) {
        debugPrint("✅ Schedule created successfully");
        fetchUserScheduledPayments(refreshData: true);
        return true;
      } else {
        debugPrint("❌ Failed to create schedule: ${response.message}");
        showCustomToast(response.message ?? "Failed to create schedule");
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Exception creating schedule: $e");
      debugPrint("Stack trace: $stackTrace");
      showCustomToast("Error creating scheduled payment");
      return false;
    }
  }

  Future<bool> createScheduleFromPaymentDetails({
    required String userId,
    required num amount,
    required String provider,
    required String deviceNumber,
    required String productId,
    required String duration,
    String? phoneNumber,
  }) async {
    try {
      debugPrint("🔄 Creating schedule from payment details...");

      final scheduleInfo = {
        'userId': userId,
        'amount': amount,
        'runningStatus': true,
        'paymentType': 'Cable',
        'duration': duration,
        'bankName': '',
        'bankCode': '',
        'accountNumber': '',
        'provider': provider,
        'deviceNumber': deviceNumber,
        'deviceType': 'decoder',
        'phoneNumber': phoneNumber ?? '',
        'product_id': productId,
      };

      return await createSchedule(scheduleInfo);
    } catch (e) {
      debugPrint("❌ Exception in createScheduleFromPaymentDetails: $e");
      return false;
    }
  }

  // =============================================================================
  // Schedule Configuration
  // =============================================================================

  void setSchedule(EScheduleType type) {
    paymentFrequency.value = type;
    notifyListeners();
  }

  List<String> get formattedDates {
    final schedule = selectedSchedule.value;
    if (schedule == null) return [];
    
    try {
      return calculateNextPaymentDates(schedule);
    } catch (e) {
      debugPrint("❌ Error generating payment dates: $e");
      return [];
    }
  }

  bool shouldUseCachedData(String userId) {
    return lastUserId == userId &&
           lastDataFetch != null &&
           DateTime.now().difference(lastDataFetch!) < cacheLifetime;
  }

  void updateCacheInfo(String userId) {
    lastUserId = userId;
    lastDataFetch = DateTime.now();
  }

  bool isResponseValid(dynamic response) {
    return response?.success == true && response?.data != null;
  }

  void handleBadResponse(dynamic response) {
    if (response?.statusCode == 404) {
      userSchedules.value = [];
    } else {
      final errorMessage = response?.message ?? "Unknown server error";
      debugPrint(" Server error: $errorMessage");
      showErrorMessage(errorMessage);
    }
  }

  ScheduledPayment? findScheduleInMemory(String scheduleId) {
    try {
      return userSchedules.value.firstWhere(
        (schedule) => schedule.id == scheduleId,
      );
    } catch (e) {
      return null;
    }
  }

  void setActiveSchedule(ScheduledPayment schedule) {
    selectedSchedule.value = schedule;
    paymentFrequency.value = parseFrequencyType(schedule.duration);
    hasReminder.value = schedule.reminderEnabled ?? false;
  }

  void parseRecentPayments(Map<String, dynamic> scheduleData) {
    try {
      final paymentsData = scheduleData['recentPayments'];
      if (paymentsData is List) {
        paymentHistory.value = paymentsData
            .map((json) => RecentPayment.fromJson(json))
            .toList();
      }
    } catch (e) {
      debugPrint(" Failed to parse recent payments: $e");
      paymentHistory.value = [];
    }
  }

  void removeScheduleFromMemory(String scheduleId) {
    userSchedules.value = userSchedules.value
        .where((schedule) => schedule.id != scheduleId)
        .toList();
  }

  bool validateScheduleInput(Map<String, dynamic> data) {
    final requiredFields = ['userId', 'amount', 'provider', 'duration'];
    for (final field in requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        showCustomToast("Missing required information");
        return false;
      }
    }
    return true;
  }

  void updateLoadingState(bool loading) {
    if (loadingUserSchedules.value != loading) {
      loadingUserSchedules.value = loading;
      notifyListeners();
    }
  }

  void updateDetailsLoadingState(bool loading) {
    if (loadingScheduleData.value != loading) {
      loadingScheduleData.value = loading;
      notifyListeners();
    }
  }

  void showErrorMessage(String message) {
    showCustomToast(message);
  }



  EScheduleType? parseFrequencyType(String? duration) {
  if (duration == null) return null;
  
  final cleanDuration = duration.toLowerCase().trim();
  
  if (cleanDuration.contains('week')) {
    return EScheduleType.week;
  } else if (cleanDuration.contains('month')) {
    return EScheduleType.month;
  } else {
    return EScheduleType.month;
  }
}


  List<String> calculateNextPaymentDates(ScheduledPayment schedule) {
    final List<String> dates = [];
    DateTime nextDate = DateTime.now();
    final intervalDays = getIntervalDays(schedule.duration);

    const maxDates = 4;
    for (int i = 0; i < maxDates; i++) {
      nextDate = nextDate.add(Duration(days: intervalDays));
      dates.add(formatPaymentDate(nextDate));
    }

    return dates;
  }

  int getIntervalDays(String? duration) {
    switch (duration?.toLowerCase().trim()) {
      case 'week':
        return 7;
      case 'month':
        return 30;
      case 'year':
        return 365;
      default:
        return 30;
    }
  }

  String formatPaymentDate(DateTime date) {
    try {
      final formatter = DateFormat('d MMM', 'en_US');
      return formatter.format(date);
    } catch (e) {
      debugPrint("❌ Date formatting error: $e");
      return date.day.toString();
    }
  }

  // =============================================================================
  // Cleanup
  // =============================================================================

  @override
  void dispose() {
    userSchedules.dispose();
    loadingUserSchedules.dispose();
    selectedSchedule.dispose();
    paymentHistory.dispose();
    loadingScheduleData.dispose();
    hasReminder.dispose();
    paymentFrequency.dispose();
    
    super.dispose();
  }
}