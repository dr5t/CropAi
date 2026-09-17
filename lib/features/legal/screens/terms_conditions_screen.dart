import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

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
          'Terms & Conditions',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: onSurface,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.go('/privacy'),
            child: const Text('Privacy', style: TextStyle(color: AppColors.primaryLight)),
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
                                  color: AppColors.primary.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.gavel_rounded, color: AppColors.primary, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'CropAI Terms of Service',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: onSurface,
                                      ),
                                    ),
                                    Text(
                                      'Effective Date: September 2026 · Version 1.2',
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

                          _legalSection(
                            title: '1. Acceptance of Terms',
                            body:
                                'By downloading, accessing, or using CropAI (via web portal, mobile application, or API integration), you agree to be bound by these Terms and Conditions. If you do not agree to these terms, please do not use our agricultural intelligence services.',
                            onSurface: onSurface,
                          ),

                          _legalSection(
                            title: '2. Agronomic AI & Yield Forecasting Disclaimer',
                            body:
                                'CropAI utilizes artificial intelligence, statistical machine learning, OpenWeatherMap meteorological inputs, NASA POWER solar datasets, and Sentinel-2 satellite NDVI telemetry to calculate estimated crop yields, irrigation needs, and pest/disease predictions.\n\n'
                                'IMPORTANT NOTICE: All yield outputs, harvest timeline predictions, and disease diagnostics are informational advisories and statistical approximations. They do not constitute guaranteed agricultural outcomes. Actual crop yields depend on unaccountable microclimates, unforeseen extreme weather occurrences, soil variations, mechanical failures, and manual farming practices.',
                            onSurface: onSurface,
                            isWarning: true,
                          ),

                          _legalSection(
                            title: '3. Farm Data Ownership & Privacy',
                            body:
                                'You retain 100% ownership of your farm boundaries, harvest records, and soil property entries. By using CropAI, you grant us a non-exclusive, royalty-free license to analyze aggregated, anonymized agronomic data solely to enhance predictive neural models and improve regional farming intelligence.',
                            onSurface: onSurface,
                          ),

                          _legalSection(
                            title: '4. Sensor & Satellite Telemetry',
                            body:
                                'Satellite and remote sensing imagery depend on public and commercial satellite orbits (e.g., ESA Sentinel, NASA POWER). CropAI does not warrant uninterrupted availability of real-time satellite imagery in the event of persistent cloud cover, sensor maintenance, or third-party API rate limits.',
                            onSurface: onSurface,
                          ),

                          _legalSection(
                            title: '5. User Responsibilities & Account Security',
                            body:
                                'You are responsible for maintaining the confidentiality of your account credentials, providing accurate farm acreage and geographical coordinates, and ensuring that any plant pathology photos uploaded do not violate privacy rights.',
                            onSurface: onSurface,
                          ),

                          _legalSection(
                            title: '6. Limitation of Liability',
                            body:
                                'Under no circumstances shall CropAI, its developers, partners, or data contributors be liable for direct, indirect, incidental, or consequential crop loss, financial deficits, or equipment damages resulting from reliance on the software or service downtime.',
                            onSurface: onSurface,
                          ),

                          _legalSection(
                            title: '7. Amendments & Contact',
                            body:
                                'We reserve the right to revise these terms as agricultural regulations and technological capabilities evolve. Continued use constitutes acceptance. For inquiries, contact legal@cropai.app.',
                            onSurface: onSurface,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Text(
                        '© 2026 CropAI Inc. All rights reserved.',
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

  Widget _legalSection({
    required String title,
    required String body,
    required Color onSurface,
    bool isWarning = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Container(
        padding: isWarning ? const EdgeInsets.all(16) : EdgeInsets.zero,
        decoration: isWarning
            ? BoxDecoration(
                color: AppColors.warning.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.warning.withOpacity(0.25)),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isWarning ? AppColors.warning : onSurface,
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
      ),
    );
  }
}
