import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/glass_card.dart';

class PermissionHelper {
  /// Request Location Permission with Pre-alert and Mobile Re-prompt
  static Future<bool> requestLocation({
    required BuildContext context,
    required VoidCallback onGranted,
    VoidCallback? onDenied,
  }) async {
    // 1. Check current status
    LocationPermission currentPerm = await Geolocator.checkPermission();
    if (currentPerm == LocationPermission.whileInUse ||
        currentPerm == LocationPermission.always) {
      onGranted();
      return true;
    }

    if (!context.mounted) return false;

    // 2. Show pre-permission alert dialog
    final bool? proceed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _PermissionAlertDialog(
        icon: Icons.location_on_rounded,
        iconColor: AppColors.primary,
        title: 'Location Access Required',
        description:
            'CropAI needs your farm\'s location coordinates to fetch real-time OpenWeatherMap data, NASA solar telemetry, and satellite soil moisture for precision yield forecasting.',
        privacyNote:
            '🔒 Your location data is encrypted and strictly used for agronomic calculations.',
        primaryButtonText: 'Allow Location',
        onPrimaryPressed: () => Navigator.of(ctx).pop(true),
        onCancelPressed: () => Navigator.of(ctx).pop(false),
      ),
    );

    if (proceed != true) {
      onDenied?.call();
      return false;
    }

    // 3. Request platform permission
    LocationPermission requestedPerm = await Geolocator.requestPermission();
    if (requestedPerm == LocationPermission.whileInUse ||
        requestedPerm == LocationPermission.always) {
      onGranted();
      return true;
    }

    // 4. Denied or permanently denied -> Re-prompt on Mobile / Web
    if (!context.mounted) return false;

    final bool isPermanent = requestedPerm == LocationPermission.deniedForever;

    final bool? retryOrSettings = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _PermissionRePromptDialog(
        icon: Icons.location_off_rounded,
        title: 'Location Permission Needed',
        message: isPermanent
            ? 'Location access is permanently disabled for CropAI. Please open your device App Settings to enable location.'
            : 'Without location access, CropAI cannot determine hyper-local climate and satellite telemetry for your farm.',
        isPermanentlyDenied: isPermanent,
        onOpenSettings: () async {
          Navigator.of(ctx).pop(false);
          await Geolocator.openAppSettings();
        },
        onRetry: () => Navigator.of(ctx).pop(true),
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    );

    if (retryOrSettings == true && context.mounted) {
      // Re-ask again as requested by user
      return requestLocation(
        context: context,
        onGranted: onGranted,
        onDenied: onDenied,
      );
    } else {
      onDenied?.call();
      return false;
    }
  }

  /// Request Camera Permission with Pre-alert and Mobile Re-prompt
  static Future<bool> requestCamera({
    required BuildContext context,
    required VoidCallback onGranted,
    VoidCallback? onDenied,
  }) async {
    if (kIsWeb) {
      // Browsers prompt natively on image capture
      onGranted();
      return true;
    }

    // 1. Check current status on mobile
    final status = await ph.Permission.camera.status;
    if (status.isGranted) {
      onGranted();
      return true;
    }

    if (!context.mounted) return false;

    // 2. Show pre-permission alert dialog
    final bool? proceed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _PermissionAlertDialog(
        icon: Icons.camera_alt_rounded,
        iconColor: AppColors.info,
        title: 'Camera Access Required',
        description:
            'CropAI uses your camera to photograph crop leaves, stems, and fruits for Computer Vision AI plant pathology and pest identification.',
        privacyNote:
            '🔒 Photos are only analyzed for crop health and never stored without your consent.',
        primaryButtonText: 'Allow Camera',
        onPrimaryPressed: () => Navigator.of(ctx).pop(true),
        onCancelPressed: () => Navigator.of(ctx).pop(false),
      ),
    );

    if (proceed != true) {
      onDenied?.call();
      return false;
    }

    // 3. Request platform permission
    final newStatus = await ph.Permission.camera.request();
    if (newStatus.isGranted) {
      onGranted();
      return true;
    }

    // 4. Denied -> Re-prompt on Mobile
    if (!context.mounted) return false;

    final isPermanent = newStatus.isPermanentlyDenied;

    final bool? retryOrSettings = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _PermissionRePromptDialog(
        icon: Icons.no_photography_rounded,
        title: 'Camera Permission Needed',
        message: isPermanent
            ? 'Camera permission has been blocked. Please enable Camera permissions in your device Settings to scan crops.'
            : 'CropAI cannot scan diseased leaves without camera access. Would you like to grant permission now?',
        isPermanentlyDenied: isPermanent,
        onOpenSettings: () async {
          Navigator.of(ctx).pop(false);
          await ph.openAppSettings();
        },
        onRetry: () => Navigator.of(ctx).pop(true),
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    );

    if (retryOrSettings == true && context.mounted) {
      return requestCamera(
        context: context,
        onGranted: onGranted,
        onDenied: onDenied,
      );
    } else {
      onDenied?.call();
      return false;
    }
  }
}

/// Pre-Permission Explanatory Dialog
class _PermissionAlertDialog extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final String privacyNote;
  final String primaryButtonText;
  final VoidCallback onPrimaryPressed;
  final VoidCallback onCancelPressed;

  const _PermissionAlertDialog({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.privacyNote,
    required this.primaryButtonText,
    required this.onPrimaryPressed,
    required this.onCancelPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: iconColor.withOpacity(0.15),
                  border: Border.all(color: iconColor.withOpacity(0.3), width: 2),
                ),
                child: Icon(icon, color: iconColor, size: 34),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13.5,
                  height: 1.5,
                  color: onSurface.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        privacyNote,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11.5,
                          color: AppColors.primaryLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onCancelPressed,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: onSurface.withOpacity(0.2)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Not Now',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w600,
                          color: onSurface.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onPrimaryPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        primaryButtonText,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Re-Prompt Dialog When Denied
class _PermissionRePromptDialog extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final bool isPermanentlyDenied;
  final VoidCallback onOpenSettings;
  final VoidCallback onRetry;
  final VoidCallback onCancel;

  const _PermissionRePromptDialog({
    required this.icon,
    required this.title,
    required this.message,
    required this.isPermanentlyDenied,
    required this.onOpenSettings,
    required this.onRetry,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.warning.withOpacity(0.15),
                  border: Border.all(color: AppColors.warning.withOpacity(0.3), width: 2),
                ),
                child: Icon(icon, color: AppColors.warning, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  height: 1.5,
                  color: onSurface.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        side: BorderSide(color: onSurface.withOpacity(0.2)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          color: onSurface.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (isPermanentlyDenied)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onOpenSettings,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.warning,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Open Settings',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.bold,
                            color: Colors.black86,
                          ),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onRetry,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Try Again',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
