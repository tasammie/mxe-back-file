import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/core/services/encryption-service.dart';

class BioMetricsService {
  final LocalAuthentication _auth = LocalAuthentication();
  final StorageService _storageService = getIt<StorageService>();
  final EncryptionService _encryptionService = getIt<EncryptionService>();

  bool _canAuthenticateWithBiometrics = false;
  bool _isChecked = false;
  List<BiometricType> _availableBiometrics = [];

  bool get canAuthenticateWithBiometrics => _canAuthenticateWithBiometrics;
  List<BiometricType> get availableBiometrics => _availableBiometrics;

  /// Check if device supports biometric authentication
  Future<bool> checkSupport() async {
    if (_isChecked) {
      return _canAuthenticateWithBiometrics;
    }

    debugPrint('🔐 Checking biometric support...');

    try {
      // Check device support and available biometrics
      final canCheckBiometrics = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();
      _availableBiometrics = await _auth.getAvailableBiometrics();

      _canAuthenticateWithBiometrics = canCheckBiometrics && isSupported;
      _isChecked = true;

      debugPrint('✅ Biometric support: $_canAuthenticateWithBiometrics');
      debugPrint('📱 Available biometrics: $_availableBiometrics');

      return _canAuthenticateWithBiometrics;
    } catch (e) {
      debugPrint('❌ Biometric check error: $e');
      _canAuthenticateWithBiometrics = false;
      _isChecked = true;
      return false;
    }
  }

  /// Check if user has enabled biometric authentication
  Future<bool> isBiometricEnabled() async {
    try {
      final enabled = await _storageService.getBool(toggleBiometrics);
      return enabled ?? false;
    } catch (e) {
      debugPrint('❌ Error checking biometric preference: $e');
      return false;
    }
  }

  /// Enable or disable biometric authentication
  Future<void> setBiometricEnabled(bool enabled) async {
    try {
      await _storageService.setBool(toggleBiometrics, enabled);
      debugPrint('✅ Biometric preference set to: $enabled');
    } catch (e) {
      debugPrint('❌ Error setting biometric preference: $e');
    }
  }

  /// Get the primary biometric type for the current device
  String getPrimaryBiometricType() {
    if (_availableBiometrics.contains(BiometricType.face)) {
      return 'Face ID';
    } else if (_availableBiometrics.contains(BiometricType.fingerprint)) {
      return 'Fingerprint';
    } else if (_availableBiometrics.contains(BiometricType.iris)) {
      return 'Iris';
    }
    return 'Biometric';
  }

  /// Authenticate user with biometrics
  Future<bool> authenticateWithBiometrics({
    String? reason,
    bool biometricOnly = true,
  }) async {
    if (!_canAuthenticateWithBiometrics) {
      debugPrint('❌ Biometrics not supported on this device');
      return false;
    }

    try {
      final reasonText = reason ?? 'Please authenticate to continue';

      debugPrint('🔐 Starting biometric authentication...');

      final didAuthenticate = await _auth.authenticate(
        localizedReason: reasonText,
        options: AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: biometricOnly,
          useErrorDialogs: true,
        ),
      );

      if (didAuthenticate) {
        debugPrint('✅ Biometric authentication successful');
      } else {
        debugPrint('❌ Biometric authentication failed');
      }

      return didAuthenticate;
    } on PlatformException catch (e) {
      debugPrint('❌ Biometric authentication error: $e');
      _handleBiometricError(e);
      return false;
    } catch (e) {
      debugPrint('❌ Unexpected biometric error: $e');
      return false;
    }
  }

  /// Handle biometric authentication errors
  void _handleBiometricError(PlatformException error) {
    switch (error.code) {
      case 'NotAvailable':
        "Biometric authentication not available".toast();
        break;
      case 'NotEnrolled':
        "No biometric credentials enrolled".toast();
        break;
      case 'PermanentlyLockedOut':
        "Biometric authentication is permanently locked".toast();
        break;
      case 'LockedOut':
        "Biometric authentication is temporarily locked".toast();
        break;
      case 'UserCancel':
        debugPrint('User cancelled biometric authentication');
        break;
      default:
        "Biometric authentication error: ${error.message}".toast();
    }
  }

  /// Check if user has stored credentials for biometric login
  Future<bool> hasStoredCredentials() async {
    try {
      final hasAuthInfo = _encryptionService.hasEncryptedPassword ?? false;
      final biometricEnabled = await isBiometricEnabled();

      return hasAuthInfo && biometricEnabled;
    } catch (e) {
      debugPrint('❌ Error checking stored credentials: $e');
      return false;
    }
  }

  /// Clear biometric state and preferences
  Future<void> clear() async {
    try {
      _isChecked = false;
      _canAuthenticateWithBiometrics = false;
      _availableBiometrics.clear();

      // Clear biometric preference
      await _storageService.deleteItem(key: toggleBiometrics);

      debugPrint("🧼 Biometrics state cleared");
    } catch (e) {
      debugPrint('❌ Error clearing biometric state: $e');
    }
  }

  /// Get biometric authentication status summary
  Future<Map<String, dynamic>> getBiometricStatus() async {
    final support = await checkSupport();
    final enabled = await isBiometricEnabled();
    final hasCredentials = await hasStoredCredentials();

    return {
      'supported': support,
      'enabled': enabled,
      'hasCredentials': hasCredentials,
      'availableTypes': _availableBiometrics.map((e) => e.toString()).toList(),
      'primaryType': getPrimaryBiometricType(),
    };
  }
}
