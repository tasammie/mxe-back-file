import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/services/biometric-auth-controller.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/locator.dart';

/// A widget for managing biometric authentication settings
class BiometricSettingsWidget extends StatefulWidget {
  final VoidCallback? onBiometricToggled;
  final bool showTitle;
  final String title;
  final String subtitle;

  const BiometricSettingsWidget({
    super.key,
    this.onBiometricToggled,
    this.showTitle = true,
    this.title = 'Biometric Authentication',
    this.subtitle = 'Use your fingerprint or face to sign in',
  });

  @override
  State<BiometricSettingsWidget> createState() =>
      _BiometricSettingsWidgetState();
}

class _BiometricSettingsWidgetState extends State<BiometricSettingsWidget> {
  final BiometricAuthController _biometricController =
      getIt<BiometricAuthController>();

  bool _isLoading = false;
  bool _isEnabled = false;
  bool _isSupported = false;
  bool _hasCredentials = false;
  String _biometricType = 'Biometric';

  @override
  void initState() {
    super.initState();
    _loadBiometricStatus();
  }

  Future<void> _loadBiometricStatus() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final status = await _biometricController.getBiometricStatus();

      setState(() {
        _isEnabled = status['enabled'] ?? false;
        _isSupported = status['deviceSupported'] ?? false;
        _hasCredentials = status['credentialsAvailable'] ?? false;
        _biometricType = status['primaryType'] ?? 'Biometric';
      });
    } catch (e) {
      debugPrint('❌ Error loading biometric status: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleBiometricAuth(bool value) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      bool success;

      if (value) {
        // Enable biometric authentication
        success = await _biometricController.enableBiometricAuth();
      } else {
        // Disable biometric authentication
        success = await _biometricController.disableBiometricAuth();
      }

      if (success) {
        setState(() {
          _isEnabled = value;
        });

        widget.onBiometricToggled?.call();
      }
    } catch (e) {
      debugPrint('❌ Error toggling biometric auth: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showEnableBiometricDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Enable $_biometricType'),
        content: Text(
          'Would you like to enable $_biometricType authentication? '
          'You can always disable this later in settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _toggleBiometricAuth(true);
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  void _showDisableBiometricDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Disable $_biometricType'),
        content: Text(
          'Are you sure you want to disable $_biometricType authentication? '
          'You will need to use your PIN to sign in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _toggleBiometricAuth(false);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Disable'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isSupported) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showTitle) ...[
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Biometric Status Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.grey[200]!,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              // Biometric Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _isEnabled ? AppColors.primaryColor : Colors.grey[300],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getBiometricIcon(),
                  color: _isEnabled ? Colors.white : Colors.grey[600],
                  size: 24,
                ),
              ),

              const SizedBox(width: 16),

              // Status Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _biometricType,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isEnabled
                          ? 'Authentication enabled'
                          : 'Authentication disabled',
                      style: TextStyle(
                        fontSize: 14,
                        color:
                            _isEnabled ? Colors.green[600] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),

              // Toggle Switch
              if (_hasCredentials) ...[
                Switch(
                  value: _isEnabled,
                  onChanged: _isLoading
                      ? null
                      : (value) {
                          if (value) {
                            _showEnableBiometricDialog();
                          } else {
                            _showDisableBiometricDialog();
                          }
                        },
                  activeColor: AppColors.primaryColor,
                ),
              ] else ...[
                TextButton(
                  onPressed: _isLoading ? null : _showEnableBiometricDialog,
                  child: const Text('Setup'),
                ),
              ],
            ],
          ),
        ),

        // Additional Info
        if (_isEnabled) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 16,
                color: Colors.blue[600],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'You can now use $_biometricType to sign in to your account',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue[600],
                  ),
                ),
              ),
            ],
          ),
        ],

        // Loading Indicator
        if (_isLoading) ...[
          const SizedBox(height: 16),
          const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
        ],
      ],
    );
  }

  IconData _getBiometricIcon() {
    switch (_biometricType.toLowerCase()) {
      case 'face id':
        return Icons.face;
      case 'fingerprint':
        return Icons.fingerprint;
      case 'iris':
        return Icons.visibility;
      default:
        return Icons.fingerprint;
    }
  }
}

/// A simple biometric toggle switch
class BiometricToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final bool enabled;

  const BiometricToggleSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 16),
        ],
        Switch(
          value: value,
          onChanged: enabled ? onChanged : null,
          activeColor: AppColors.primaryColor,
        ),
      ],
    );
  }
}
