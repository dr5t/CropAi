import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';

class CookiePolicyScreen extends StatelessWidget {
  const CookiePolicyScreen({super.key});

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
          'Cookie Policy',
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
            onPressed: () => context.go('/privacy'),
            child: const Text('Privacy', style: TextStyle(color: AppColors.primaryLight)),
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
                                  color: AppColors.accent.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.cookie_outlined, color: AppColors.accent, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'CropAI Cookie & Storage Policy',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: onSurface,
                                      ),
                                    ),
                                    Text(
                                      'Web Cookies, LocalStorage & IndexedDB Storage',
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

                          _cookieSection(
                            title: '1. What Are Cookies and Local Web Storage?',
                            body:
                                'Cookies and web storage technologies (like HTML5 LocalStorage, SessionStorage, and IndexedDB) are small data files placed on your browser or device. They enable web applications to remember your session, save language preferences, and support fast offline calculations.',
                            onSurface: onSurface,
                          ),

                          _cookieSection(
                            title: '2. How CropAI Uses Cookies & Storage',
                            body:
                                '• Essential Operational Storage: Keeps you securely logged in, stores authentication tokens, and powers the offline caching layer (Hive and LocalStorage) so you can access crop telemetry in remote farmlands without internet.\n'
                                '• Preference Cookies: Memorizes your selected interface language (English, Hindi, Marathi) and UI theme mode (Dark vs Light).\n'
                                '• Analytical & Diagnostic Telemetry: Measures route load times, satellite tile render efficiency, and UI responsiveness to deliver an optimal user experience.',
                            onSurface: onSurface,
                          ),

                          _cookieSection(
                            title: '3. Categories of Cookies We Use',
                            body:
                                '1. Strictly Necessary: Required for core system functionality, cryptographic security, and offline databases.\n'
                                '2. Functional / Preferences: Preserves farmer customization settings.\n'
                                '3. Performance / Analytics: Non-personally identifiable diagnostic tracking.',
                            onSurface: onSurface,
                          ),

                          _cookieSection(
                            title: '4. Controlling & Clearing Cookies',
                            body:
                                'You can control or clear cookies and local storage through your web browser settings at any time (Settings > Privacy & Security > Cookies and Site Data). Please note that disabling essential web storage will disable offline crop caching and requires re-entering credentials upon each visit.',
                            onSurface: onSurface,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Text(
                        '© 2026 CropAI Inc. · cookie-management@cropai.app',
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

  Widget _cookieSection({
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
