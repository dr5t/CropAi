import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/core/widgets/animated_button.dart';
import 'package:cropai/core/constants/app_constants.dart';

class SoilInputScreen extends StatefulWidget {
  final String farmId;
  const SoilInputScreen({super.key, required this.farmId});
  @override
  State<SoilInputScreen> createState() => _SoilInputScreenState();
}

class _SoilInputScreenState extends State<SoilInputScreen> {
  String _soilType = 'Loamy';
  double _ph = 7.0;
  double _moisture = 55.0;
  double _nitrogen = 50.0;
  double _phosphorus = 40.0;
  double _potassium = 45.0;

  String _phLabel(double v) {
    if (v < 5) return 'Strongly Acidic';
    if (v < 6) return 'Moderately Acidic';
    if (v < 7) return 'Slightly Acidic';
    if (v == 7) return 'Neutral';
    if (v < 8) return 'Slightly Alkaline';
    return 'Strongly Alkaline';
  }

  Color _phColor(double v) {
    if (v < 5.5) return AppColors.danger;
    if (v < 6.5) return AppColors.warning;
    if (v <= 7.5) return AppColors.success;
    return AppColors.warning;
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Soil Data Input'),
          leading: BackButton(
              onPressed: () => context.go('/crop-selection',
                  extra: {'farmId': widget.farmId})),
        ),
        body: SafeArea(
          child: Stack(
            children: [
              const Positioned(
                top: 0,
                right: 0,
                child: GlowOrb(alignment: Alignment.topRight, size: 200),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('🧪', style: TextStyle(fontSize: 24)),
                          const SizedBox(width: 10),
                          Text(
                            'Soil Type',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppConstants.soilTypes.map((s) {
                          final sel = _soilType == s;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _soilType = s),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: sel
                                    ? AppColors.soil.withOpacity(0.25)
                                    : AppColors.glassWhite,
                                borderRadius: AppRadius.chipBR,
                                border: Border.all(
                                    color: sel
                                        ? AppColors.soil
                                        : AppColors.glassBorder),
                              ),
                              child: Text(
                                s,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: sel
                                      ? AppColors.soil
                                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                  fontWeight: sel
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sliderSection(
                        emoji: '⚗️',
                        title: 'Soil pH',
                        value: _ph,
                        min: 4,
                        max: 10,
                        divisions: 60,
                        onChanged: (v) => setState(() => _ph = v),
                        valueLabel: _ph.toStringAsFixed(1),
                        subLabel: _phLabel(_ph),
                        color: _phColor(_ph),
                        suffix: 'pH',
                      ),
                      Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12), height: 28),
                      _sliderSection(
                        emoji: '💧',
                        title: 'Soil Moisture',
                        value: _moisture,
                        min: 0,
                        max: 100,
                        divisions: 100,
                        onChanged: (v) => setState(() => _moisture = v),
                        valueLabel: '${_moisture.toStringAsFixed(0)}%',
                        color: AppColors.info,
                        suffix: '%',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('🌱', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          Text(
                            'Nutrients (kg/acre)',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _sliderSection(
                        emoji: 'N',
                        title: 'Nitrogen (N)',
                        value: _nitrogen,
                        min: 0,
                        max: 200,
                        divisions: 200,
                        onChanged: (v) => setState(() => _nitrogen = v),
                        valueLabel: _nitrogen.toStringAsFixed(0),
                        color: AppColors.success,
                        suffix: 'kg',
                      ),
                      Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12), height: 28),
                      _sliderSection(
                        emoji: 'P',
                        title: 'Phosphorus (P)',
                        value: _phosphorus,
                        min: 0,
                        max: 200,
                        divisions: 200,
                        onChanged: (v) => setState(() => _phosphorus = v),
                        valueLabel: _phosphorus.toStringAsFixed(0),
                        color: AppColors.accent,
                        suffix: 'kg',
                      ),
                      Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12), height: 28),
                      _sliderSection(
                        emoji: 'K',
                        title: 'Potassium (K)',
                        value: _potassium,
                        min: 0,
                        max: 200,
                        divisions: 200,
                        onChanged: (v) => setState(() => _potassium = v),
                        valueLabel: _potassium.toStringAsFixed(0),
                        color: AppColors.danger,
                        suffix: 'kg',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AnimatedGlassButton(
                  label: 'Run AI Prediction',
                  icon: Icons.psychology_rounded,
                  onPressed: () => context.go(
                    '/prediction',
                    extra: {
                      'farmId': widget.farmId,
                      'cropId': 'wheat',
                      'cropName': 'Wheat',
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }

  Widget _sliderSection({
    required String emoji,
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required void Function(double) onChanged,
    required String valueLabel,
    required Color color,
    required String suffix,
    String? subLabel,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: AppRadius.smallBR,
              ),
              child: Center(
                child: emoji.length == 1 && !emoji.contains(RegExp(r'[A-Za-z]'))
                    ? Text(emoji,
                        style: const TextStyle(fontSize: 16))
                    : Text(
                        emoji,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          color: color,
                          fontSize: 13,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  if (subLabel != null)
                    Text(
                      subLabel,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11,
                        color: color,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: AppRadius.chipBR,
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Text(
                valueLabel,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            thumbColor: color,
            inactiveTrackColor: color.withOpacity(0.2),
            overlayColor: color.withOpacity(0.1),
            trackHeight: 4,
            thumbShape:
                const RoundSliderThumbShape(enabledThumbRadius: 8),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
