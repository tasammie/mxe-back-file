// import 'dart:convert';

// import 'package:flutter/foundation.dart';
// import 'package:intl/intl.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/enum/eSchedule.dart';
// import 'package:mxe_mobile/core/model/request/schedule_payment.dart';
// import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class SchedulePaymentViewModel extends BaseViewModel {
//   final transactionsApi = getIt<TransactionsApiService>();

//   // State for list page
//   final ValueNotifier<List<ScheduledPayment>> scheduledPayments =
//       ValueNotifier([]);
//   final ValueNotifier<bool> isLoadingSchedules = ValueNotifier(false);

//   // State for edit page
//   final ValueNotifier<ScheduledPayment?> currentSchedule = ValueNotifier(null);
//   final ValueNotifier<List<RecentPayment>> recentPayments = ValueNotifier([]);
//   final ValueNotifier<bool> isLoadingDetails = ValueNotifier(false);
//   final ValueNotifier<bool> reminderEnabled = ValueNotifier(false);
//   final ValueNotifier<bool> isUpdatingReminder = ValueNotifier(false);

//   // Current schedule type for frequency updates
//   final ValueNotifier<EScheduleType?> scheduleType = ValueNotifier(null);

//   // =============================================================================
//   // LIST PAGE METHODS
//   // =============================================================================

//   Future<void> fetchUserScheduledPayments() async {
//     final userId = userService.userCredentials.value.id;
//     if (userId?.isEmpty != false) {
//       debugPrint("❌ User ID not available");
//       return;
//     }

//     isLoadingSchedules.value = true;
//     try {
//       debugPrint("🔄 Fetching scheduled payments for user: $userId");

//       final response = await transactionsApi.getUserScheduledPayments(userId!);

//       if (response.success == true && response.data != null) {
//         final List<dynamic> rawData = response.data as List;
//         scheduledPayments.value =
//             rawData.map((json) => ScheduledPayment.fromJson(json)).toList();

//         debugPrint(
//             "✅ Loaded ${scheduledPayments.value.length} scheduled payments");
//       } else {
//         // Handle 404 as "no scheduled payments" - not an error
//         if (response.statusCode == 404) {
//           debugPrint("📝 No scheduled payments found for user");
//           scheduledPayments.value = [];
//         } else {
//           debugPrint(
//               "❌ Failed to fetch scheduled payments: ${response.message}");
//           scheduledPayments.value = [];
//         }
//       }
//     } catch (e) {
//       debugPrint("❌ Exception fetching scheduled payments: $e");
//       scheduledPayments.value = [];
//     } finally {
//       isLoadingSchedules.value = false;
//       notifyListeners();
//     }
//   }

//   // =============================================================================
//   // EDIT PAGE METHODS
//   // =============================================================================

//   Future<void> fetchScheduleDetails(String scheduleId) async {
//     isLoadingDetails.value = true;
//     try {
//       debugPrint("🔄 Fetching schedule details for ID: $scheduleId");

//       final response = await transactionsApi.getScheduleDetailsById(scheduleId);

//       if (response.success == true && response.data != null) {
//         currentSchedule.value = ScheduledPayment.fromJson(response.data);
//         scheduleType.value =
//             _parseScheduleType(currentSchedule.value!.duration);
//         reminderEnabled.value = currentSchedule.value!.reminderEnabled ?? false;

//         // Extract recent payments if available
//         if (response.data['recentPayments'] != null) {
//           final List<dynamic> paymentsData = response.data['recentPayments'];
//           recentPayments.value =
//               paymentsData.map((json) => RecentPayment.fromJson(json)).toList();
//         }

//         debugPrint("✅ Schedule details loaded successfully");
//       } else {
//         debugPrint("❌ Failed to fetch schedule details: ${response.message}");
//         showCustomToast(response.message ?? "Failed to load schedule details");
//       }
//     } catch (e) {
//       debugPrint("❌ Exception fetching schedule details: $e");
//       showCustomToast("Error loading schedule details");
//     } finally {
//       isLoadingDetails.value = false;
//       notifyListeners();
//     }
//   }

//   // Future<void> fetchScheduleDetails(String scheduleId) async {
//   //   isLoadingDetails.value = true;
//   //   try {
//   //     debugPrint("🔄 Fetching schedule details for ID: $scheduleId");

//   //     // ✅ FIRST: Try to find it in the existing scheduled payments
//   //     await fetchUserScheduledPayments();

//   //     final existingSchedule = scheduledPayments.value.firstWhere(
//   //       (schedule) => schedule.id == scheduleId,
//   //       orElse: () => throw Exception("Schedule not found"),
//   //     );

//   //     // ✅ Set the current schedule from the list data
//   //     currentSchedule.value = existingSchedule;
//   //     scheduleType.value = _parseScheduleType(currentSchedule.value!.duration);
//   //     reminderEnabled.value = currentSchedule.value!.reminderEnabled ?? false;

//   //     debugPrint("✅ Schedule details loaded from list data");
//   //     debugPrint("📋 Reminder enabled: ${reminderEnabled.value}");
//   //     debugPrint("📋 Schedule ID: ${currentSchedule.value!.id}");

//   //     // ✅ FALLBACK: If list approach fails, try the details API
//   //   } catch (e) {
//   //     debugPrint("⚠️ Fallback to details API: $e");

//   //     try {
//   //       final response =
//   //           await transactionsApi.getScheduleDetailsById(scheduleId);

//   //       if (response.success == true && response.data != null) {
//   //         currentSchedule.value = ScheduledPayment.fromJson(response.data);
//   //         scheduleType.value =
//   //             _parseScheduleType(currentSchedule.value!.duration);
//   //         reminderEnabled.value =
//   //             currentSchedule.value!.reminderEnabled ?? false;

//   //         // Extract recent payments if available
//   //         if (response.data['recentPayments'] != null) {
//   //           final List<dynamic> paymentsData = response.data['recentPayments'];
//   //           recentPayments.value = paymentsData
//   //               .map((json) => RecentPayment.fromJson(json))
//   //               .toList();
//   //         }

//   //         debugPrint("✅ Schedule details loaded from API");
//   //       } else {
//   //         debugPrint("❌ Failed to fetch schedule details: ${response.message}");
//   //         showCustomToast(
//   //             response.message ?? "Failed to load schedule details");
//   //       }
//   //     } catch (apiError) {
//   //       debugPrint("❌ Exception fetching schedule details from API: $apiError");
//   //       showCustomToast("Error loading schedule details");
//   //     }
//   //   } finally {
//   //     isLoadingDetails.value = false;
//   //     notifyListeners();
//   //   }
//   // }

//   Future<bool> stopScheduledPayment(String scheduleId, {String? reason}) async {
//     try {
//       debugPrint("🛑 Stopping scheduled payment: $scheduleId");

//       final response = await transactionsApi.stopScheduledPayment(scheduleId,
//           reason: reason);

//       if (response.success == true) {
//         debugPrint("✅ Schedule stopped successfully");
//         showCustomToast("Scheduled payment stopped successfully",
//             success: true);

//         // Refresh the schedules list
//         await fetchUserScheduledPayments();
//         return true;
//       } else {
//         debugPrint("❌ Failed to stop schedule: ${response.message}");
//         showCustomToast(response.message ?? "Failed to stop scheduled payment");
//         return false;
//       }
//     } catch (e) {
//       debugPrint("❌ Exception stopping schedule: $e");
//       showCustomToast("Error stopping scheduled payment");
//       return false;
//     }
//   }

//   Future<void> updateReminderSettings(String scheduleId, bool enabled) async {
//     try {
//       debugPrint("🔔 Updating reminder settings: $scheduleId -> $enabled");

//       final response =
//           await transactionsApi.updateReminderSettings(scheduleId, enabled);

//       if (response.success == true) {
//         reminderEnabled.value = enabled;
//         debugPrint("✅ Reminder settings updated");
//         showCustomToast("Reminder ${enabled ? 'enabled' : 'disabled'}",
//             success: true);
//       } else {
//         debugPrint("❌ Failed to update reminder: ${response.message}");
//         showCustomToast("Failed to update reminder settings");
//         // Revert the UI change
//         reminderEnabled.value = !enabled;
//       }
//       notifyListeners();
//     } catch (e) {
//       debugPrint("❌ Exception updating reminder: $e");
//       showCustomToast("Error updating reminder settings");
//       reminderEnabled.value = !enabled;
//       notifyListeners();
//     }
//   }

//   // =============================================================================
//   // SCHEDULE CREATION - Enhanced with retry logic
//   // =============================================================================

//   Future<bool> createSchedule(Map<String, dynamic> scheduleData) async {
//     try {
//       debugPrint("🔄 Creating new scheduled payment...");

//       final response = await transactionsApi.createSchedulePayment(
//           scheduleData: scheduleData);

//       if (response.success == true) {
//         debugPrint("✅ Schedule created successfully");
//         return true;
//       } else {
//         debugPrint("❌ Failed to create schedule: ${response.message}");
//         return false;
//       }
//     } catch (e) {
//       debugPrint("❌ Exception creating schedule: $e");
//       return false;
//     }
//   }

//   /// Standalone method to create schedule payment when payment succeeds but response fails
//   Future<bool> createScheduleFromPaymentDetails({
//     required String userId,
//     required num amount,
//     required String provider,
//     required String deviceNumber,
//     required String productId,
//     required String duration,
//     String? phoneNumber,
//   }) async {
//     try {
//       debugPrint("🔄 Creating schedule from payment details...");

//       final scheduleData = {
//         'userId': userId,
//         'amount': amount,
//         'runningStatus': true,
//         'paymentType': 'Cable',
//         'duration': duration,
//         'bankName': '',
//         'bankCode': '',
//         'accountNumber': '',
//         'provider': provider,
//         'deviceNumber': deviceNumber,
//         'deviceType': 'decoder',
//         'phoneNumber': phoneNumber ?? '',
//         'product_id': productId,
//       };

//       return await createSchedule(scheduleData);
//     } catch (e) {
//       debugPrint("❌ Exception in createScheduleFromPaymentDetails: $e");
//       return false;
//     }
//   }

//   // =============================================================================
//   // SCHEDULE TYPE MANAGEMENT
//   // =============================================================================

//   void setSchedule(EScheduleType type) {
//     scheduleType.value = type;
//     notifyListeners();
//   }

//   EScheduleType? _parseScheduleType(String? duration) {
//     if (duration == null) return null;

//     switch (duration.toLowerCase()) {
//       case 'week':
//         return EScheduleType.week;
//       case 'month':
//         return EScheduleType.month;

//       default:
//         return EScheduleType.month;
//     }
//   }

//   // =============================================================================
//   // NEXT PAYMENT DATES CALCULATION
//   // =============================================================================

//   List<String> get formattedDates {
//     if (currentSchedule.value == null) return [];
//     return _generateNextPaymentDates(currentSchedule.value!);
//   }

//   List<String> _generateNextPaymentDates(ScheduledPayment schedule) {
//     final List<String> dates = [];
//     DateTime nextDate = DateTime.now();

//     // Calculate next payment based on schedule type
//     final daysToAdd = _getDaysForScheduleType(schedule.duration);

//     for (int i = 0; i < 4; i++) {
//       nextDate = nextDate.add(Duration(days: daysToAdd));
//       dates.add(_formatDate(nextDate));
//     }

//     return dates;
//   }

//   int _getDaysForScheduleType(String? duration) {
//     switch (duration?.toLowerCase()) {
//       case 'week':
//         return 7;
//       case 'month':
//         return 30;
//       case 'year':
//         return 365;
//       default:
//         return 30;
//     }
//   }

//   String _formatDate(DateTime date) {
//     final formatter = DateFormat('d MMMM', 'en_US');
//     return formatter.format(date);
//   }

//   // =============================================================================
//   // CLEANUP
//   // =============================================================================

//   @override
//   void dispose() {
//     scheduledPayments.dispose();
//     isLoadingSchedules.dispose();
//     currentSchedule.dispose();
//     recentPayments.dispose();
//     isLoadingDetails.dispose();
//     reminderEnabled.dispose();
//     scheduleType.dispose();
//     super.dispose();
//   }
// }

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
      debugPrint("❌ User ID not available");
      showErrorMessage("User not authenticated");
      return;
    }

    if (!refreshData && shouldUseCachedData(userId!)) {
      debugPrint("📋 Using cached scheduled payments");
      return;
    }

    if (loadingUserSchedules.value) {
      debugPrint("⏳ Already loading scheduled payments");
      return;
    }

    updateLoadingState(true);
    
    try {
      debugPrint("🔄 Fetching scheduled payments for user: $userId");

      final response = await transactionsApi.getUserScheduledPayments(userId ?? '');

      if (!isResponseValid(response)) {
        handleBadResponse(response);
        return;
      }

      final serverData = response.data;
      if (serverData is! List) {
        debugPrint("❌ Invalid data format: expected List, got ${serverData.runtimeType}");
        showErrorMessage("Invalid server response format");
        return;
      }

      final parsedPayments = <ScheduledPayment>[];
      for (final item in serverData) {
        try {
          parsedPayments.add(ScheduledPayment.fromJson(item));
        } catch (e) {
          debugPrint("⚠️ Skipping invalid payment item: $e");
          // Continue processing other items instead of failing completely
        }
      }

      userSchedules.value = parsedPayments;
      updateCacheInfo(userId ?? '');
      
      debugPrint("✅ Loaded ${parsedPayments.length} scheduled payments");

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
      debugPrint("❌ Invalid schedule ID");
      showErrorMessage("Invalid schedule ID");
      return;
    }

    if (loadingScheduleData.value) {
      debugPrint("⏳ Already loading schedule details");
      return;
    }

    updateDetailsLoadingState(true);
    
    try {
      debugPrint("🔄 Fetching schedule details for ID: $scheduleId");

      final cachedSchedule = findScheduleInMemory(scheduleId);
      if (cachedSchedule != null) {
        setActiveSchedule(cachedSchedule);
        debugPrint("✅ Schedule details loaded from cache");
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

      debugPrint("✅ Schedule details loaded successfully");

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
      debugPrint("🛑 Stopping scheduled payment: $scheduleId");

      final response = await transactionsApi.stopScheduledPayment(
        scheduleId,
        reason: reason ?? "User requested cancellation"
      );

      if (isResponseValid(response)) {
        debugPrint("✅ Schedule stopped successfully");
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
      debugPrint("❌ Invalid schedule ID for reminder update");
      return;
    }

    final previousState = hasReminder.value;
    
    try {
      // Update UI immediately for better user experience
      hasReminder.value = enabled;
      notifyListeners();

      debugPrint("🔔 Updating reminder settings: $scheduleId -> $enabled");

      final response = await transactionsApi.updateReminderSettings(scheduleId, enabled);

      if (isResponseValid(response)) {
        debugPrint("✅ Reminder settings updated");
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

  // =============================================================================
  // Helper Methods
  // =============================================================================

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
      debugPrint("📝 No data found");
      userSchedules.value = [];
    } else {
      final errorMessage = response?.message ?? "Unknown server error";
      debugPrint("❌ Server error: $errorMessage");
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
      debugPrint("⚠️ Failed to parse recent payments: $e");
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
        debugPrint("❌ Missing required field: $field");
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

  // EScheduleType? parseFrequencyType(String? duration) {
  //   if (duration == null) return null;
    
  //   switch (duration.toLowerCase().trim()) {
  //     case 'week':
  //       return EScheduleType.week;
  //     case 'month':
  //       return EScheduleType.month;
     
  //     default:
  //       debugPrint("⚠️ Unknown schedule type: $duration");
  //       return EScheduleType.month;
  //   }
  // }

  EScheduleType? parseFrequencyType(String? duration) {
  if (duration == null) return null;
  
  final cleanDuration = duration.toLowerCase().trim();
  
  // ✅ Handle the actual API format "Every Month", "Every Week", etc.
  if (cleanDuration.contains('week')) {
    return EScheduleType.week;
  } else if (cleanDuration.contains('month')) {
    return EScheduleType.month;
  } else {
    // ✅ Don't log as unknown, just default to month
    debugPrint("📅 Duration '$duration' defaulting to monthly");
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