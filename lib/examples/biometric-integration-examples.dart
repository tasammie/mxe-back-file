import 'package:flutter/material.dart';
import 'package:mxe_mobile/widgets/biometric-auth-widget.dart';
import 'package:mxe_mobile/widgets/biometric-settings-widget.dart';
import 'package:mxe_mobile/core/services/biometric-auth-controller.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';

/// Comprehensive examples of how to integrate biometric authentication
/// into your existing Flutter app
class BiometricIntegrationExamples {
  /// Example 1: Replace the existing fingerprint icon in login UI
  /// with a functional biometric authentication button
  static Widget createLoginBiometricButton({
    required VoidCallback onSuccess,
    required VoidCallback onFallback,
  }) {
    return BiometricButton(
      onPressed: onSuccess,
      reason: 'Login to your account',
      size: 48,
      backgroundColor: Colors.blue,
      iconColor: Colors.white,
    );
  }

  /// Example 2: Add biometric authentication to the login form
  static Widget createLoginBiometricSection({
    required VoidCallback onBiometricSuccess,
    required VoidCallback onBiometricFailure,
    required VoidCallback onFallbackToPin,
  }) {
    return Column(
      children: [
        // Existing login form fields...

        const SizedBox(height: 20),

        // Biometric authentication section
        BiometricAuthWidget(
          reason: 'Login to your account',
          onSuccess: onBiometricSuccess,
          onFailure: onBiometricFailure,
          onFallback: onFallbackToPin,
          showFallbackButton: true,
          fallbackButtonText: 'Use PIN Instead',
          size: 64,
        ),

        const SizedBox(height: 20),

        // Regular login button as fallback
        ElevatedButton(
          onPressed: onFallbackToPin,
          child: const Text('Login with PIN'),
        ),
      ],
    );
  }

  /// Example 3: Add biometric authentication to profile settings
  static Widget createProfileBiometricSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Security Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Biometric settings widget
        BiometricSettingsWidget(
          onBiometricToggled: () {
            // Handle biometric toggle
            debugPrint('Biometric authentication toggled');
          },
        ),

        const SizedBox(height: 24),

        // Other security settings...
        const ListTile(
          leading: Icon(Icons.lock),
          title: Text('Change PIN'),
          trailing: Icon(Icons.arrow_forward_ios),
        ),

        const ListTile(
          leading: Icon(Icons.security),
          title: Text('Two-Factor Authentication'),
          trailing: Icon(Icons.arrow_forward_ios),
        ),
      ],
    );
  }

  /// Example 4: Add biometric authentication to sensitive operations
  static Widget createSensitiveOperationBiometric({
    required String operation,
    required VoidCallback onAuthenticated,
    required VoidCallback onCancelled,
  }) {
    return Column(
      children: [
        Text(
          'Confirm $operation',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Please authenticate to continue with this operation',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        BiometricAuthWidget(
          reason: 'Confirm $operation',
          onSuccess: onAuthenticated,
          onFailure: () {
            // Handle authentication failure
            debugPrint('Biometric authentication failed');
          },
          onFallback: () {
            // Handle fallback (e.g., show PIN input)
            debugPrint('User chose fallback authentication');
          },
          showFallbackButton: true,
          fallbackButtonText: 'Use PIN Instead',
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: onCancelled,
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  /// Example 5: Show biometric authentication as a modal sheet
  static void showBiometricAuthSheet({
    required BuildContext context,
    required String title,
    required String reason,
    required VoidCallback onSuccess,
    VoidCallback? onFailure,
    VoidCallback? onFallback,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BiometricAuthSheet(
        title: title,
        reason: reason,
        onSuccess: onSuccess,
        onFailure: onFailure,
        onFallback: onFallback,
      ),
    );
  }

  /// Example 6: Check biometric availability before showing UI
  static Future<bool> checkBiometricAvailability() async {
    try {
      final biometricController = getIt<BiometricAuthController>();
      final status = await biometricController.getBiometricStatus();
      return status['canUse'] ?? false;
    } catch (e) {
      debugPrint('❌ Error checking biometric availability: $e');
      return false;
    }
  }

  /// Example 7: Conditional biometric UI based on availability
  static Widget createConditionalBiometricUI({
    required Widget biometricWidget,
    required Widget fallbackWidget,
  }) {
    return FutureBuilder<bool>(
      future: checkBiometricAvailability(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final isAvailable = snapshot.data ?? false;

        if (isAvailable) {
          return biometricWidget;
        } else {
          return fallbackWidget;
        }
      },
    );
  }

  /// Example 8: Biometric authentication for app launch
  static Widget createAppLaunchBiometric({
    required VoidCallback onAuthenticated,
    required VoidCallback onFallback,
  }) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock_outline,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 24),
            const Text(
              'Welcome Back',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please authenticate to continue',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            BiometricAuthWidget(
              reason: 'Unlock your account',
              onSuccess: onAuthenticated,
              onFailure: () {
                debugPrint('Biometric authentication failed');
              },
              onFallback: onFallback,
              showFallbackButton: true,
              fallbackButtonText: 'Use PIN Instead',
              size: 80,
            ),
          ],
        ),
      ),
    );
  }

  /// Example 9: Biometric authentication for transactions
  static Widget createTransactionBiometric({
    required String amount,
    required String recipient,
    required VoidCallback onAuthenticated,
    required VoidCallback onCancelled,
  }) {
    return Column(
      children: [
        // Transaction details
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                'Confirm Transaction',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Amount:'),
                  Text(
                    amount,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Recipient:'),
                  Text(
                    recipient,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Biometric authentication
        BiometricAuthWidget(
          reason: 'Confirm transaction',
          onSuccess: onAuthenticated,
          onFailure: () {
            debugPrint('Transaction authentication failed');
          },
          onFallback: () {
            debugPrint('User chose PIN authentication');
          },
          showFallbackButton: true,
          fallbackButtonText: 'Use PIN Instead',
        ),

        const SizedBox(height: 16),

        TextButton(
          onPressed: onCancelled,
          child: const Text('Cancel Transaction'),
        ),
      ],
    );
  }

  /// Example 10: Biometric authentication for settings changes
  static Widget createSettingsBiometric({
    required String settingName,
    required VoidCallback onAuthenticated,
    required VoidCallback onCancelled,
  }) {
    return Column(
      children: [
        Text(
          'Change $settingName',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'This is a sensitive setting. Please authenticate to continue.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        BiometricAuthWidget(
          reason: 'Change $settingName',
          onSuccess: onAuthenticated,
          onFailure: () {
            debugPrint('Settings change authentication failed');
          },
          onFallback: () {
            debugPrint('User chose PIN authentication for settings');
          },
          showFallbackButton: true,
          fallbackButtonText: 'Use PIN Instead',
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: onCancelled,
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

/// Usage examples and integration patterns
class BiometricUsageExamples {
  /// How to use biometric authentication in your existing login flow
  static void demonstrateLoginIntegration() {
    // 1. Replace the existing fingerprint icon with BiometricButton
    // 2. Handle success and failure cases
    // 3. Provide fallback to PIN authentication

    debugPrint('''
    🔐 Biometric Login Integration:
    
    1. Replace the existing fingerprint icon in login.ui.dart:
       - Find the SvgPicture.asset('fingerprint'.svg) widget
       - Replace it with BiometricButton widget
       - Handle onPressed callback for successful authentication
    
    2. Update the login view model:
       - The biometricAuth() method is already updated
       - It now uses BiometricAuthController
    
    3. Add fallback handling:
       - Show PIN input when biometrics fail
       - Provide clear user feedback
    ''');
  }

  /// How to add biometric settings to profile
  static void demonstrateProfileIntegration() {
    debugPrint('''
    ⚙️ Biometric Settings Integration:
    
    1. Add BiometricSettingsWidget to profile settings:
       - Import the widget
       - Add it to your settings list
       - Handle onBiometricToggled callback
    
    2. Example placement in profile settings:
       - Security section
       - Above or below PIN change option
       - With clear descriptions
    
    3. Handle state changes:
       - Update UI when biometrics are enabled/disabled
       - Show appropriate feedback messages
    ''');
  }

  /// How to use biometric authentication for sensitive operations
  static void demonstrateSensitiveOperations() {
    debugPrint('''
    🔒 Sensitive Operations Integration:
    
    1. Use BiometricAuthWidget for:
       - Money transfers
       - PIN changes
       - Account deletions
       - Security settings
    
    2. Always provide fallback options:
       - PIN authentication
       - Clear cancellation paths
    
    3. Handle authentication states:
       - Success: proceed with operation
       - Failure: show error and retry option
       - Cancelled: return to previous state
    ''');
  }
}
