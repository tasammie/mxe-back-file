import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/services/biometric-auth-controller.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/locator.dart';

/// A reusable widget for biometric authentication
class BiometricAuthWidget extends StatefulWidget {
  final String? reason;
  final VoidCallback? onSuccess;
  final VoidCallback? onFailure;
  final VoidCallback? onFallback;
  final bool showFallbackButton;
  final String fallbackButtonText;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final bool enabled;

  const BiometricAuthWidget({
    super.key,
    this.reason,
    this.onSuccess,
    this.onFailure,
    this.onFallback,
    this.showFallbackButton = true,
    this.fallbackButtonText = 'Use PIN Instead',
    this.icon,
    this.backgroundColor,
    this.iconColor,
    this.size = 56.0,
    this.enabled = true,
  });

  @override
  State<BiometricAuthWidget> createState() => _BiometricAuthWidgetState();
}

class _BiometricAuthWidgetState extends State<BiometricAuthWidget> {
  final BiometricAuthController _biometricController =
      getIt<BiometricAuthController>();
  bool _isLoading = false;
  bool _isAvailable = false;
  String _biometricType = 'Biometric';

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    try {
      final status = await _biometricController.getBiometricStatus();
      setState(() {
        _isAvailable = status['canUse'] ?? false;
        _biometricType = status['primaryType'] ?? 'Biometric';
      });
    } catch (e) {
      debugPrint('❌ Error checking biometric availability: $e');
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    if (!widget.enabled || _isLoading || !_isAvailable) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await _biometricController.authenticateWithBiometrics();

      if (success) {
        widget.onSuccess?.call();
      } else {
        widget.onFailure?.call();
      }
    } catch (e) {
      debugPrint('❌ Biometric authentication error: $e');
      widget.onFailure?.call();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showFallbackDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Use PIN Instead'),
        content: Text(
            'Would you like to authenticate using your PIN instead of $_biometricType?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onFallback?.call();
            },
            child: const Text('Use PIN'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAvailable) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Biometric Button
        GestureDetector(
          onTap: _authenticateWithBiometrics,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.backgroundColor ?? AppColors.primaryColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(
                    widget.icon ?? _getBiometricIcon(),
                    color: widget.iconColor ?? Colors.white,
                    size: widget.size * 0.4,
                  ),
          ),
        ),

        const SizedBox(height: 8),

        // Biometric Type Label
        Text(
          _biometricType,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),

        // Fallback Button
        if (widget.showFallbackButton) ...[
          const SizedBox(height: 16),
          TextButton(
            onPressed: _showFallbackDialog,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              minimumSize: const Size(0, 36),
            ),
            child: Text(
              widget.fallbackButtonText,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.primaryColor,
                fontWeight: FontWeight.w500,
              ),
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

/// A simple biometric button for quick authentication
class BiometricButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String? reason;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final bool enabled;

  const BiometricButton({
    super.key,
    this.onPressed,
    this.reason,
    this.icon,
    this.backgroundColor,
    this.iconColor,
    this.size = 48.0,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return BiometricAuthWidget(
      reason: reason,
      onSuccess: onPressed,
      icon: icon,
      backgroundColor: backgroundColor,
      iconColor: iconColor,
      size: size,
      enabled: enabled,
      showFallbackButton: false,
    );
  }
}

/// A biometric authentication sheet that can be shown as a modal
class BiometricAuthSheet extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String reason;
  final VoidCallback? onSuccess;
  final VoidCallback? onFailure;
  final VoidCallback? onFallback;
  final bool showFallbackButton;

  const BiometricAuthSheet({
    super.key,
    this.title = 'Authenticate',
    this.subtitle,
    required this.reason,
    this.onSuccess,
    this.onFailure,
    this.onFallback,
    this.showFallbackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          const SizedBox(height: 24),

          // Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],

          const SizedBox(height: 32),

          // Biometric Widget
          BiometricAuthWidget(
            reason: reason,
            onSuccess: onSuccess,
            onFailure: onFailure,
            onFallback: onFallback,
            showFallbackButton: showFallbackButton,
            size: 80,
          ),

          const SizedBox(height: 24),

          // Cancel Button
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
