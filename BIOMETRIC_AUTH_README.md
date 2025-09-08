# 🔐 Biometric Authentication System

This document explains how to use the biometric authentication system implemented in your Flutter app.

## 🚀 Overview

The biometric authentication system provides secure, user-friendly authentication using:
- **Fingerprint** (Android & iOS)
- **Face ID** (iPhone X and newer)
- **Touch ID** (iPhone 6s to iPhone 8)
- **Iris Scanner** (Samsung devices)

## 📱 Platform Support

| Platform | Supported Biometrics | Requirements |
|----------|---------------------|--------------|
| **Android** | Fingerprint, Face, Iris | Android 6.0+ (API 23+) |
| **iOS** | Face ID, Touch ID | iOS 9.0+ |

## 🏗️ Architecture

The system follows clean architecture principles with these components:

```
lib/
├── core/services/
│   ├── biometrics-service.dart          # Core biometric functionality
│   ├── biometric-auth-controller.dart   # Authentication flow controller
│   └── storage-service.dart             # Secure credential storage
├── widgets/
│   ├── biometric-auth-widget.dart       # Reusable biometric UI
│   └── biometric-settings-widget.dart   # Settings management UI
└── examples/
    └── biometric-integration-examples.dart # Integration examples
```

## 🔧 Setup

### 1. Dependencies

The system uses these packages (already in your project):
- `local_auth` - Platform biometric APIs
- `flutter_secure_storage` - Secure credential storage

### 2. Service Registration

Services are automatically registered in `lib/locator.dart`:
```dart
getIt.registerLazySingleton(() => BioMetricsService());
getIt.registerLazySingleton(() => BiometricAuthController());
```

### 3. Platform Configuration

#### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.USE_BIOMETRIC" />
<uses-permission android:name="android.permission.USE_FINGERPRINT" />
```

#### iOS (`ios/Runner/Info.plist`)
```xml
<key>NSFaceIDUsageDescription</key>
<string>This app uses Face ID to authenticate you securely.</string>
```

## 🎯 Usage Examples

### Basic Biometric Authentication

```dart
import 'package:mxe_mobile/widgets/biometric-auth-widget.dart';

// Simple biometric button
BiometricButton(
  onPressed: () {
    // Handle successful authentication
    print('User authenticated successfully!');
  },
  reason: 'Login to your account',
)
```

### Full Biometric Widget with Fallback

```dart
BiometricAuthWidget(
  reason: 'Confirm transaction',
  onSuccess: () {
    // Proceed with operation
    proceedWithTransaction();
  },
  onFailure: () {
    // Handle authentication failure
    showError('Authentication failed');
  },
  onFallback: () {
    // Show PIN input
    showPinInput();
  },
  showFallbackButton: true,
  fallbackButtonText: 'Use PIN Instead',
)
```

### Biometric Settings in Profile

```dart
import 'package:mxe_mobile/widgets/biometric-settings-widget.dart';

BiometricSettingsWidget(
  onBiometricToggled: () {
    // Handle biometric toggle
    refreshSecuritySettings();
  },
)
```

## 🔄 Integration with Existing UI

### 1. Replace Fingerprint Icon in Login

**Before (existing code):**
```dart
SvgPicture.asset(
  'fingerprint'.svg,
  width: 20.w,
  height: 20.h,
  color: AppColors.primaryDark,
),
```

**After (with biometric functionality):**
```dart
BiometricButton(
  onPressed: () => model.biometricAuth(),
  reason: 'Login to your account',
  size: 20,
  backgroundColor: AppColors.primaryDark,
  iconColor: Colors.white,
)
```

### 2. Add to Profile Settings

```dart
// In your profile settings screen
Column(
  children: [
    // Existing settings...
    
    const SizedBox(height: 24),
    
    // Biometric authentication settings
    BiometricSettingsWidget(
      onBiometricToggled: () {
        // Refresh UI or show confirmation
      },
    ),
    
    // More settings...
  ],
)
```

### 3. Use for Sensitive Operations

```dart
// Before allowing money transfer
BiometricAuthWidget(
  reason: 'Confirm transfer of ₦50,000',
  onSuccess: () {
    // Proceed with transfer
    executeTransfer();
  },
  onFallback: () {
    // Show PIN input
    showPinVerification();
  },
  showFallbackButton: true,
)
```

## 🎨 Customization

### Custom Styling

```dart
BiometricAuthWidget(
  backgroundColor: Colors.blue,
  iconColor: Colors.white,
  size: 80,
  fallbackButtonText: 'Use Password Instead',
)
```

### Custom Icons

```dart
BiometricButton(
  icon: Icons.security, // Custom icon
  backgroundColor: AppColors.primaryColor,
  size: 56,
)
```

## 🔒 Security Features

### 1. Secure Storage
- Credentials stored in `flutter_secure_storage`
- Encrypted using device's secure enclave
- Automatically cleared on app uninstall

### 2. Fallback Mechanisms
- PIN authentication when biometrics fail
- Clear user feedback for all states
- Graceful degradation for unsupported devices

### 3. Error Handling
- Comprehensive error messages
- User-friendly fallback options
- Secure error logging

## 📊 Status Monitoring

### Check Biometric Availability

```dart
final biometricController = getIt<BiometricAuthController>();
final status = await biometricController.getBiometricStatus();

print('Supported: ${status['supported']}');
print('Enabled: ${status['enabled']}');
print('Has Credentials: ${status['hasCredentials']}');
print('Primary Type: ${status['primaryType']}');
```

### Monitor State Changes

```dart
BiometricSettingsWidget(
  onBiometricToggled: () {
    // Refresh UI or show confirmation
    setState(() {
      // Update UI state
    });
  },
)
```

## 🚨 Error Handling

### Common Error Scenarios

1. **Device Not Supported**
   - Widget automatically hides
   - No action needed

2. **Biometrics Not Enrolled**
   - Shows helpful message
   - Guides user to device settings

3. **Authentication Failed**
   - Clear error message
   - Fallback to PIN option

4. **Hardware Issues**
   - Graceful degradation
   - User-friendly error messages

### Error Recovery

```dart
BiometricAuthWidget(
  onFailure: () {
    // Show retry option or fallback
    showRetryDialog();
  },
  onFallback: () {
    // Always provide PIN alternative
    showPinInput();
  },
)
```

## 🧪 Testing

### Test on Different Devices

1. **Physical Android Device**
   - Test fingerprint scanner
   - Test face recognition (if available)

2. **Physical iOS Device**
   - Test Touch ID
   - Test Face ID

3. **Simulator/Emulator**
   - Test fallback behavior
   - Test error scenarios

### Test Scenarios

- ✅ Successful authentication
- ❌ Failed authentication
- 🔄 Fallback to PIN
- 📱 Device compatibility
- 🔒 Security settings changes

## 📈 Performance Considerations

### Optimization Features

- **Lazy Loading**: Services initialized on demand
- **Caching**: Biometric status cached after first check
- **Background Processing**: Heavy operations don't block UI
- **Timeout Handling**: Prevents hanging on slow devices

### Android 14 Optimizations

- Shorter timeouts for physical devices
- Optimized service initialization
- Background task management
- Memory-efficient caching

## 🔄 Migration Guide

### From Existing Implementation

1. **Update Imports**
   ```dart
   // Old
   import 'package:mxe_mobile/core/services/biometrics-service.dart';
   
   // New
   import 'package:mxe_mobile/widgets/biometric-auth-widget.dart';
   ```

2. **Replace Service Calls**
   ```dart
   // Old
   final biometrics = getIt<BioMetricsService>();
   await biometrics.authenticateWithBiometrics(...);
   
   // New
   final controller = getIt<BiometricAuthController>();
   await controller.authenticateWithBiometrics();
   ```

3. **Update UI Components**
   ```dart
   // Old: Custom biometric button
   // New: BiometricButton widget
   ```

## 🆘 Troubleshooting

### Common Issues

1. **Biometrics Not Working**
   - Check device support
   - Verify permissions
   - Check if biometrics are enrolled

2. **App Crashes on Biometric Call**
   - Ensure services are registered
   - Check for null dependencies
   - Verify platform-specific setup

3. **UI Not Updating**
   - Check setState calls
   - Verify callback handling
   - Ensure proper widget lifecycle

### Debug Information

Enable debug logging:
```dart
// Check biometric status
final status = await getIt<BiometricAuthController>().getBiometricStatus();
debugPrint('Biometric Status: $status');
```

## 📚 API Reference

### BiometricAuthController

| Method | Description | Returns |
|--------|-------------|---------|
| `authenticateWithBiometrics()` | Perform biometric authentication | `Future<bool>` |
| `enableBiometricAuth()` | Enable biometric authentication | `Future<bool>` |
| `disableBiometricAuth()` | Disable biometric authentication | `Future<bool>` |
| `getBiometricStatus()` | Get comprehensive status | `Future<Map>` |
| `canUseBiometricAuth()` | Check if biometrics can be used | `Future<bool>` |

### BiometricAuthWidget

| Property | Type | Description |
|----------|------|-------------|
| `reason` | `String?` | Authentication reason |
| `onSuccess` | `VoidCallback?` | Success callback |
| `onFailure` | `VoidCallback?` | Failure callback |
| `onFallback` | `VoidCallback?` | Fallback callback |
| `showFallbackButton` | `bool` | Show fallback button |
| `size` | `double` | Widget size |
| `backgroundColor` | `Color?` | Custom background color |

## 🤝 Contributing

When modifying the biometric system:

1. **Follow Clean Architecture** principles
2. **Maintain Platform Compatibility** (iOS & Android)
3. **Add Comprehensive Error Handling**
4. **Update Documentation** for any changes
5. **Test on Multiple Devices** and scenarios

## 📄 License

This biometric authentication system is part of your MXE Mobile app and follows the same licensing terms.

---

**Need Help?** Check the examples in `lib/examples/biometric-integration-examples.dart` for comprehensive usage patterns.
