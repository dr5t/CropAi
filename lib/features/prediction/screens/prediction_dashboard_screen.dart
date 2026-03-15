import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/core/widgets/animated_button.dart';
import 'package:cropai/core/models/models.dart';
import 'package:cropai/features/prediction/services/ai_prediction_service.dart';

class PredictionDashboardScreen extends StatefulWidget {
  final String farmId;
  final String cropId;
  final String cropName;
  const PredictionDashboardScreen({
    super.key,
    required this.farmId,
    required this.cropId,
    required this.cropName,
  });
  @override
  State<PredictionDashboardScreen> createState() =>
      _PredictionDashboardScreenState();
}

class _PredictionDashboardScreenState
    extends State<PredictionDashboardScreen> {
  PredictionModel? _prediction;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _runPrediction();
  }

  Future<void> _runPrediction() async {
    await Future.delayed(const Duration(seconds: 2));
    final weather = WeatherModel.demo();
    final farm = FarmModel(
      id: widget.farmId,
      farmerId: 'farmer_1',
      name: 'My Farm',
      latitude: 20.0,
      longitude: 74.0,
      areaAcres: 4.5,
      soilType: 'Loamy',
      phLevel: 6.8,
      moisturePercent: 55.0,
      nitrogen: 60.0,
      phosphorus: 40.0,
      potassium: 45.0,
      createdAt: DateTime.now(),
    );
    final prediction = AIPredictionService().predict(
      farm: farm,
      cropId: widget.cropId,
      cropName: widget.cropName,
      weather: weather,
    );
    if (mounted) {
      setState(() {
      _prediction = prediction;
      _isLoading = false;
    });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('${widget.cropName} Prediction'),
          leading: BackButton(onPressed: () => context.go('/home')),
          actions: [
            IconButton(
              icon: const Icon(Icons.share_rounded),
              onPressed: () {},
            ),
          ],
        ),
        body: _isLoading ? _buildLoading() : _buildResults(),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: GlassCard(
        margin: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🤖', style: TextStyle(fontSize: 60)),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Running AI Analysis...',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Analyzing soil, weather, and crop data',
              style: TextStyle(
                fontFamily: 'Nunito',
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            LinearProgressIndicator(
              backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    final p = _prediction!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildYieldHeroCard(p),
          const SizedBox(height: AppSpacing.md),
          _buildRiskSection(p),
          const SizedBox(height: AppSpacing.md),
          _buildRecommendations(p),
          const SizedBox(height: AppSpacing.md),
          _buildAlternativeCrops(p),
          const SizedBox(height: AppSpacing.md),
          _buildProfitCard(p),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AnimatedGlassButton(
                  label: 'View Charts',
                  icon: Icons.bar_chart_rounded,
                  onPressed: () => context.go('/visualization',
                      extra: {'predictionId': p.id}),
                  gradient: AppColors.infoGradient,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedGlassButton(
                  label: 'Full Report',
                  icon: Icons.description_rounded,
                  onPressed: () => context.go('/reports'),
                  gradient: AppColors.accentGradient,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  Widget _buildYieldHeroCard(PredictionModel p) {
    return GlassCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.primary.withOpacity(0.25),
          AppColors.primaryDark.withOpacity(0.15),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  borderRadius: AppRadius.largeBR,
                ),
                child: const Text('🌾', style: TextStyle(fontSize: 40)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.cropName,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      'Best time: ${p.bestPlantingWindow}',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.2),
                        borderRadius: AppRadius.chipBR,
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.4)),
                      ),
                      child: Text(
                        'Season: ${p.season}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              _yieldStat(
                '${p.totalYieldTons.toStringAsFixed(1)} tons',
                'Total Yield',
                '${p.yieldTonsPerAcre.toStringAsFixed(2)} t/acre',
                AppColors.primary,
              ),
              Container(
                  width: 1, height: 60, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12)),
              _yieldStat(
                '${(p.totalYieldTons * 10).toStringAsFixed(0)} qtl',
                'In Quintals',
                '${(p.yieldTonsPerAcre * 10).toStringAsFixed(1)} qtl/acre',
                AppColors.primaryLight,
              ),
              Container(
                  width: 1, height: 60, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12)),
              _yieldStat(
                p.riskLevel,
                'Risk Level',
                '${p.overallRisk.toStringAsFixed(0)}% overall',
                p.overallRisk < 30
                    ? AppColors.success
                    : p.overallRisk < 60
                        ? AppColors.warning
                        : AppColors.danger,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _yieldStat(
      String value, String label, String sub, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
            ),
          ),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 10,
              color: color.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskSection(PredictionModel p) {
    final risks = [
      {'label': 'Drought', 'value': p.droughtRisk, 'icon': '☀️'},
      {'label': 'Flood', 'value': p.floodRisk, 'icon': '🌊'},
      {'label': 'Low Yield', 'value': p.lowYieldRisk, 'icon': '📉'},
      {'label': 'Disease', 'value': p.diseaseRisk, 'icon': '🦠'},
      {'label': 'Pest', 'value': p.pestRisk, 'icon': '🐛'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Risk Analysis',
          icon: Icons.warning_amber_rounded,
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          child: Column(
            children: risks.map((r) {
              final val = (r['value'] as double);
              final color = val < 30
                  ? AppColors.riskLow
                  : val < 60
                      ? AppColors.riskMedium
                      : AppColors.riskHigh;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(r['icon'] as String,
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            r['label'] as String,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          '${val.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: AppRadius.chipBR,
                      child: LinearProgressIndicator(
                        value: val / 100,
                        backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
                        valueColor:
                            AlwaysStoppedAnimation<Color>(color),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendations(PredictionModel p) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Recommendations',
            icon: Icons.lightbulb_rounded,
          ),
          const SizedBox(height: AppSpacing.sm),
          _recCard(
            '🌱',
            'Fertilizer (per acre)',
            'N: ${p.fertilizerRecommendation['N']?.toStringAsFixed(0)} kg  '
                '·  P: ${p.fertilizerRecommendation['P']?.toStringAsFixed(0)} kg  '
                '·  K: ${p.fertilizerRecommendation['K']?.toStringAsFixed(0)} kg',
            AppColors.success,
          ),
          const SizedBox(height: AppSpacing.sm),
          _recCard(
            '💧',
            'Irrigation Schedule',
            p.irrigationSchedule,
            AppColors.info,
          ),
          const SizedBox(height: AppSpacing.sm),
          _recCard(
            '📅',
            'Best Planting Window',
            p.bestPlantingWindow,
            AppColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _recCard(String emoji, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: AppRadius.mediumBR,
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlternativeCrops(PredictionModel p) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Alternative Crops',
            subtitle: 'Better yield or profit potential',
            icon: Icons.swap_horiz_rounded,
          ),
          const SizedBox(height: AppSpacing.sm),
          ...p.alternativeCrops.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.chartColors[e.key % 6]
                              .withOpacity(0.15),
                          borderRadius: AppRadius.smallBR,
                        ),
                        child: Center(
                          child: Text(
                            '${e.key + 1}',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: AppColors.chartColors[e.key % 6],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        e.value,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildProfitCard(PredictionModel p) {
    final profit = p.profitEstimateINR;
    final profitL = profit / 100000;
    return GlassCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.accent.withOpacity(0.2),
          AppColors.accentLight.withOpacity(0.05),
        ],
      ),
      child: Row(
        children: [
          const Text('💰', style: TextStyle(fontSize: 48)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estimated Net Profit',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                  ),
                ),
                Text(
                  profitL >= 1
                      ? '₹${profitL.toStringAsFixed(2)} Lakh'
                      : '₹${profit.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
                Text(
                  'Based on ${p.totalYieldTons.toStringAsFixed(1)} tons × MSP',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
