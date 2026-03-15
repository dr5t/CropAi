import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/animated_button.dart';
import 'package:cropai/core/widgets/glass_card.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;
  String _selectedLang = 'en';

  final _pages = [
    const _OnboardingPage(
      emoji: '🌾',
      title: 'AI Crop Yield Prediction',
      description:
          'Get accurate harvest predictions powered by advanced AI. Know your expected yield before planting.',
      color: AppColors.primary,
    ),
    const _OnboardingPage(
      emoji: '🌤️',
      title: 'Real-Time Weather Insights',
      description:
          'Live weather data, 7-day forecasts, and historical rainfall analysis for smarter farming decisions.',
      color: AppColors.info,
    ),
    const _OnboardingPage(
      emoji: '🧪',
      title: 'Soil & Fertilizer Analysis',
      description:
          'Input your soil data and get precise fertilizer and irrigation recommendations.',
      color: AppColors.accent,
    ),
    const _OnboardingPage(
      emoji: '📊',
      title: 'Risk & Profit Insights',
      description:
          'Predict drought, flood, pest risks and estimate your profits before the season begins.',
      color: AppColors.danger,
    ),
    const _OnboardingPage(
      emoji: '🌍',
      title: 'Select Your Language',
      description: 'CropAI speaks your language. Choose your preferred language.',
      color: AppColors.primaryDark,
      isLanguagePage: true,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _setLanguage(String code) async {
    setState(() => _selectedLang = code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', code);
  }

  Future<void> _getStarted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', _selectedLang);
    await prefs.setBool('onboarding_done', true);
    if (mounted) context.go('/register');
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (_currentPage < _pages.length - 1)
                      TextButton(
                        onPressed: () => context.go('/register'),
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemCount: _pages.length,
                  itemBuilder: (_, i) {
                    final page = _pages[i];
                    return _buildPage(page);
                  },
                ),
              ),
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage(_OnboardingPage page) {
    return Stack(
      children: [
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: GlowOrb(
              alignment: Alignment.topCenter,
              color: AppColors.primary,
              size: 250),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: page.color.withOpacity(0.15),
                            borderRadius: AppRadius.largeBR,
                            border: Border.all(
                                color: page.color.withOpacity(0.3), width: 1),
                          ),
                          child: Center(
                            child: Text(page.emoji,
                                style: const TextStyle(fontSize: 52)),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          page.description,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 15,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            height: 1.6,
                          ),
                        ),
                        if (page.isLanguagePage) ...[
                          const SizedBox(height: AppSpacing.lg),
                          _buildLanguageSelector(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  Widget _buildLanguageSelector() {
    final langs = [
      {'code': 'en', 'name': 'English', 'flag': '🇬🇧'},
      {'code': 'hi', 'name': 'हिंदी', 'flag': '🇮🇳'},
      {'code': 'mr', 'name': 'मराठी', 'flag': '🇮🇳'},
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: langs.map((lang) {
        final selected = _selectedLang == lang['code'];
        return GestureDetector(
          onTap: () => _setLanguage(lang['code']!),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primary.withOpacity(0.2)
                  : AppColors.glassWhite,
              borderRadius: AppRadius.chipBR,
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.glassBorder,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(lang['flag']!, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  lang['name']!,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: selected ? AppColors.primary : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    fontWeight:
                        selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBottomBar() {
    final isLast = _currentPage == _pages.length - 1;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          SmoothPageIndicator(
            controller: _pageController,
            count: _pages.length,
            effect: ExpandingDotsEffect(
              dotColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.24),
              activeDotColor: AppColors.primary,
              dotHeight: 8,
              dotWidth: 8,
              expansionFactor: 3,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AnimatedGlassButton(
            label: isLast ? 'Get Started' : 'Next',
            icon: isLast ? Icons.rocket_launch_rounded : Icons.arrow_forward_rounded,
            onPressed: () {
              if (isLast) {
                _getStarted();
              } else {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage {
  final String emoji;
  final String title;
  final String description;
  final Color color;
  final bool isLanguagePage;

  const _OnboardingPage({
    required this.emoji,
    required this.title,
    required this.description,
    required this.color,
    this.isLanguagePage = false,
  });
}
