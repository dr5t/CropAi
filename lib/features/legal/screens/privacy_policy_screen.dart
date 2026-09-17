import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: onSurface, size: 20),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: Text(
          'Privacy Policy',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: onSurface,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.go('/terms'),
            child: const Text('Terms', style: TextStyle(color: AppColors.primaryLight)),
          ),
          TextButton(
            onPressed: () => context.go('/cookies'),
            child: const Text('Cookies', style: TextStyle(color: AppColors.primaryLight)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.info.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.shield_outlined, color: AppColors.info, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'CropAI Privacy Policy',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: onSurface,
                                      ),
                                    ),
                                    Text(
                                      'Compliance: GDPR, CCPA, India DPDP Act 2023',
                                      style: TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 12,
                                        color: onSurface.withOpacity(0.5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Divider(color: onSurface.withOpacity(0.1)),
                          const SizedBox(height: 16),

                          _privacySection(
                            title: '1. What Information We Collect',
                            body:
                                '• GPS & Geographical Location: Latitude and longitude of your farm or device to pull hyper-local weather, soil moisture, and satellite NDVI telemetry.\n'
                                '• Camera & Image Data: Photos of diseased crop leaves and fields submitted for AI plant pathology.\n'
                                '• Agronomic Inputs: Crop variety, sowing dates, soil type, N-P-K nutrient values, irrigation schedules, and acreage.\n'
                                '• Account Details: Farmer name, contact phone number, email address, and language preference.',
                            onSurface: onSurface,
                          ),

                          _privacySection(
                            title: '2. How Your Data Is Used',
                            body:
                                'We use the collected information strictly for:\n'
                                '• Running AI crop yield forecasting and harvest predictions.\n'
                                '• Querying OpenWeatherMap and NASA POWER for solar and precipitation telemetry.\n'
                                '• Generating automated pest and emergency frost/drought alerts.\n'
                                '• Providing offline synchronization via encrypted on-device database caches.\n'
                                'We DO NOT sell or rent your farming records to third-party advertisers.',
                            onSurface: onSurface,
                          ),

                          _privacySection(
                            title: '3. Device Permissions & Control',
                            body:
                                '• Location Permission: Used exclusively when updating weather or marking farm boundaries. You can toggle this anytime in mobile settings or browser permissions.\n'
                                '• Camera Permission: Used strictly on-demand when capturing photos of crops in the Vision AI disease scanner.\n'
                                '• Notifications: Used for critical frost alerts, pest outbreaks, and irrigation reminders.',
                            onSurface: onSurface,
                          ),

                          _privacySection(
                            title: '4. Third-Party Services & Integrations',
                            body:
                                'CropAI interacts with trusted APIs:\n'
                                '• OpenWeatherMap: Meteorological data queries.\n'
                                '• NASA POWER: Solar and meteorological historical parameters.\n'
                                '• Google Gemini / OpenAI: Vision processing for plant pathology.\n'
                                '• Google Firebase / Cloud Firestore: Secure cloud data sync.',
                            onSurface: onSurface,
                          ),

                          _privacySection(
                            title: '5. Data Security & Retention',
                            body:
                                'Your records are protected with industry-standard TLS encryption in transit and AES encryption at rest. You can request deletion of all your farm telemetry and personal profile at any time by contacting privacy@cropai.app.',
                            onSurface: onSurface,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Text(
                        'Questions regarding your privacy? Contact privacy@cropai.app',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 12,
                          color: onSurface.withOpacity(0.4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _privacySection({
    required String title,
    required String body,
    required Color onSurface,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 13.5,
              height: 1.6,
              color: onSurface.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }
}
