import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/core/widgets/animated_button.dart';

class NotFoundScreen extends StatelessWidget {
  final String? uri;
  final String? errorMessage;

  const NotFoundScreen({
    super.key,
    this.uri,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: GlassCard(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Badge / Icon
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.warning.withOpacity(0.12),
                          border: Border.all(
                            color: AppColors.warning.withOpacity(0.3),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.warning.withOpacity(0.2),
                              blurRadius: 24,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '🌾',
                            style: TextStyle(fontSize: 44),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Error Code
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [AppColors.warning, AppColors.primaryLight],
                        ).createShader(bounds),
                        child: const Text(
                          '404',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 54,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Headline
                      Text(
                        'Lost in the Fields',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Description
                      Text(
                        'The page or resource you are looking for has been moved, harvested, or does not exist.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 14,
                          color: onSurface.withOpacity(0.7),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (uri != null && uri!.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: onSurface.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: onSurface.withOpacity(0.1),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.link_off_rounded,
                                  size: 16, color: onSurface.withOpacity(0.5)),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  uri!,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'RobotoMono',
                                    fontSize: 12,
                                    color: onSurface.withOpacity(0.6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      if (errorMessage != null && errorMessage!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12,
                              color: AppColors.danger,
                            ),
                          ),
                        ),

                      const SizedBox(height: 32),

                      // Primary Button: Go to Home
                      AnimatedButton(
                        text: 'Return to Dashboard',
                        icon: Icons.home_rounded,
                        width: double.infinity,
                        height: 50,
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/home');
                          }
                        },
                      ),
                      const SizedBox(height: 12),

                      // Secondary Links
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _QuickLinkChip(
                            icon: Icons.cloud_rounded,
                            label: 'Weather',
                            onTap: () => context.go('/weather'),
                          ),
                          _QuickLinkChip(
                            icon: Icons.eco_rounded,
                            label: 'Crop Health',
                            onTap: () => context.go('/crop-health'),
                          ),
                          _QuickLinkChip(
                            icon: Icons.satellite_alt_rounded,
                            label: 'Satellite',
                            onTap: () => context.go('/satellite'),
                          ),
                          _QuickLinkChip(
                            icon: Icons.help_outline_rounded,
                            label: 'Help & Docs',
                            onTap: () => context.go('/terms'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickLinkChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickLinkChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: onSurface.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: onSurface.withOpacity(0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.primaryLight),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: onSurface.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
