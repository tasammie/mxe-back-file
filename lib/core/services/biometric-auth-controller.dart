import 'package:flutter/foundation.dart';
import 'package:mxe_mobile/core/services/biometrics-service.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/web-services/auth.api.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/core/services/encryption-service.dart';
import 'package:mxe_mobile/core/services/user.service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';

/// Controller for managing biometric authentication flow
class BiometricAuthController {
  final BioMetricsService _biometricsService = getIt<BioMetricsService>();
  // _authRepository is kept for future use when we need to access auth repository methods
  final AuthenticationRepository _authRepository =
      getIt<AuthenticationRepository>();
  final AuthenticationApiService _authApi = getIt<AuthenticationApiService>();

  /// Check if biometric authentication is available and enabled
  Future<bool> canUseBiometricAuth() async {
    try {
      final support = await _biometricsService.checkSupport();
      if (!support) return false;

      final enabled = await _biometricsService.isBiometricEnabled();
      if (!enabled) return false;

      final hasCredentials = await _biometricsService.hasStoredCredentials();
      return hasCredentials;
    } catch (e) {
      debugPrint('❌ Error checking biometric auth availability: $e');
      return false;
    }
  }

  /// Perform biometric authentication and login
  Future<bool> authenticateWithBiometrics() async {
    try {
      debugPrint('🔐 Starting biometric authentication...');

      // Check if biometric auth is available
      if (!await canUseBiometricAuth()) {
        debugPrint('❌ Biometric authentication not available');
        return false;
      }

      // Perform biometric authentication
      final authenticated = await _biometricsService.authenticateWithBiometrics(
        reason: 'Login to your account',
        biometricOnly: true,
      );

      if (!authenticated) {
        debugPrint('❌ Biometric authentication failed');
        return false;
      }

      // Biometric authentication successful, proceed with login
      return await _performBiometricLogin();
    } catch (e) {
      debugPrint('❌ Biometric authentication error: $e');
      return false;
    }
  }

  /// Perform the actual login after successful biometric authentication
  Future<bool> _performBiometricLogin() async {
    try {
      debugPrint('🔄 Performing biometric login...');

      // Get stored credentials from encryption service
      final authInfo = getIt<EncryptionService>().authInfo;
      if (authInfo?.email == null) {
        debugPrint('❌ No stored email found');
        return false;
      }

      // For biometric login, we need to get the phone number from the user service
      // or use the stored email to retrieve user details
      final userService = getIt<UserService>();
      final userCredentials = userService.userCredentials.value;

      if (userCredentials.phoneNumber == null ||
          userCredentials.phoneNumber!.isEmpty) {
        debugPrint('❌ No stored phone number found');
        return false;
      }

      // Attempt login with stored phone number
      final response =
          await _authApi.login(phoneNo: userCredentials.phoneNumber);

      if (response.isSuccess) {
        debugPrint('✅ Biometric login successful');

        // Get user details and navigate to home
        await _completeBiometricLogin();
        return true;
      } else {
        debugPrint('❌ Biometric login failed: ${response.message}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error during biometric login: $e');
      return false;
    }
  }

  /// Complete the biometric login process
  Future<void> _completeBiometricLogin() async {
    try {
      // Get user details
      await getIt<UserApiService>().getUserDetails();

      // Navigate to home (this will be handled by the calling UI)
      debugPrint('✅ Biometric login completed successfully');
    } catch (e) {
      debugPrint('⚠️ Error completing biometric login: $e');
      // Don't fail the entire process for this
    }
  }

  /// Enable biometric authentication for the current user
  Future<bool> enableBiometricAuth() async {
    try {
      // Check if device supports biometrics
      final support = await _biometricsService.checkSupport();
      if (!support) {
        "Device doesn't support biometric authentication".toast();
        return false;
      }

      // Check if user has stored credentials
      final hasCredentials = await _biometricsService.hasStoredCredentials();
      if (!hasCredentials) {
        "Please login with your credentials first to enable biometric authentication"
            .toast();
        return false;
      }

      // Enable biometric authentication
      await _biometricsService.setBiometricEnabled(true);

      "Biometric authentication enabled".toast();
      return true;
    } catch (e) {
      debugPrint('❌ Error enabling biometric auth: $e');
      "Failed to enable biometric authentication".toast();
      return false;
    }
  }

  /// Disable biometric authentication
  Future<bool> disableBiometricAuth() async {
    try {
      await _biometricsService.setBiometricEnabled(false);
      "Biometric authentication disabled".toast();
      return true;
    } catch (e) {
      debugPrint('❌ Error disabling biometric auth: $e');
      "Failed to disable biometric authentication".toast();
      return false;
    }
  }

  /// Get comprehensive biometric status
  Future<Map<String, dynamic>> getBiometricStatus() async {
    try {
      final status = await _biometricsService.getBiometricStatus();
      final canUse = await canUseBiometricAuth();

      return {
        ...status,
        'canUse': canUse,
        'deviceSupported': status['supported'],
        'userEnabled': status['enabled'],
        'credentialsAvailable': status['hasCredentials'],
      };
    } catch (e) {
      debugPrint('❌ Error getting biometric status: $e');
      return {
        'supported': false,
        'enabled': false,
        'hasCredentials': false,
        'canUse': false,
        'availableTypes': [],
        'primaryType': 'Unknown',
        'deviceSupported': false,
        'userEnabled': false,
        'credentialsAvailable': false,
      };
    }
  }

  /// Clear all biometric data and preferences
  Future<void> clearBiometricData() async {
    try {
      await _biometricsService.clear();
      debugPrint('✅ Biometric data cleared');
    } catch (e) {
      debugPrint('❌ Error clearing biometric data: $e');
    }
  }
}
