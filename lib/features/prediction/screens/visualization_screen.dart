import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';

class VisualizationScreen extends StatefulWidget {
  final String predictionId;
  const VisualizationScreen({super.key, required this.predictionId});
  @override
  State<VisualizationScreen> createState() => _VisualizationScreenState();
}

class _VisualizationScreenState extends State<VisualizationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tc;

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Yield Visualization'),
          leading: BackButton(onPressed: () => context.go('/home')),
          bottom: TabBar(
            controller: _tc,
            labelColor: AppColors.primary,
            unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
            indicatorColor: AppColors.primary,
            labelStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 12),
            tabs: const [
              Tab(text: 'Season-wise'),
              Tab(text: 'Trend'),
              Tab(text: 'Risk'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tc,
          children: [
            _buildSeasonChart(),
            _buildTrendChart(),
            _buildRiskPie(),
          ],
        ),
      ),
    );
  }

  Widget _buildSeasonChart() {
    final seasons = ['Kharif 22', 'Rabi 22', 'Kharif 23', 'Rabi 23', 'Kharif 24'];
    final actual = [6.2, 7.8, 7.1, 8.4, 8.3];
    final predicted = [6.5, 8.0, 7.3, 8.6, 8.9];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Season-wise Yield',
            subtitle: 'Actual vs Predicted yield per season',
            icon: Icons.bar_chart_rounded,
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                Row(
                  children: [
                    _legend('Actual', AppColors.primary),
                    const SizedBox(width: 16),
                    _legend('Predicted', AppColors.accent),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 240,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 12,
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, _) => Text(
                              seasons[v.toInt()],
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 9,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                              ),
                            ),
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (v, _) => Text(
                              '${v.toInt()}t',
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 9,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24),
                              ),
                            ),
                          ),
                        ),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(
                        show: true,
                        getDrawingHorizontalLine: (_) =>
                            FlLine(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), strokeWidth: 1),
                        drawVerticalLine: false,
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(seasons.length, (i) {
                        return BarChartGroupData(
                          x: i,
                          barsSpace: 4,
                          barRods: [
                            BarChartRodData(
                              toY: actual[i],
                              color: AppColors.primary,
                              width: 14,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                                topRight: Radius.circular(4),
                              ),
                            ),
                            BarChartRodData(
                              toY: predicted[i],
                              color: AppColors.accent,
                              width: 14,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                                topRight: Radius.circular(4),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Field-wise Yield',
                  icon: Icons.landscape_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                _fieldRow('North Field', 4.5, 8.3, AppColors.primary),
                _fieldRow('South Field', 2.0, 4.9, AppColors.info),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChart() {
    final spots = [
      const FlSpot(0, 5.2),
      const FlSpot(1, 6.1),
      const FlSpot(2, 5.8),
      const FlSpot(3, 7.2),
      const FlSpot(4, 7.1),
      const FlSpot(5, 7.8),
      const FlSpot(6, 8.3),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Yield Trend',
            subtitle: 'Annual performance over 7 seasons',
            icon: Icons.trending_up_rounded,
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SizedBox(
              height: 260,
              child: LineChart(
                LineChartData(
                  minY: 4,
                  maxY: 10,
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) => Text(
                          ['19', '20', '21', '22a', '22b', '23', '24'][v.toInt()],
                          style: TextStyle(
                            fontFamily: 'Poppins', fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38)),
                        ),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}t',
                          style: TextStyle(
                              fontFamily: 'Nunito', fontSize: 9, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24)),
                        ),
                      ),
                    ),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), strokeWidth: 1),
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                      ),
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (_, __, ___, ____) =>
                            FlDotCirclePainter(
                          radius: 5,
                          color: AppColors.primary,
                          strokeColor: Theme.of(context).colorScheme.onSurface,
                          strokeWidth: 2,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.primary.withOpacity(0.3),
                            AppColors.primary.withOpacity(0),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskPie() {
    final risks = [
      PieChartSectionData(value: 15, color: AppColors.success, title: 'Drought\n15%', radius: 90, titleStyle: TextStyle(fontFamily: 'Poppins', fontSize: 10, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
      PieChartSectionData(value: 8, color: AppColors.info, title: 'Flood\n8%', radius: 90, titleStyle: TextStyle(fontFamily: 'Poppins', fontSize: 10, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
      PieChartSectionData(value: 20, color: AppColors.warning, title: 'Disease\n20%', radius: 90, titleStyle: TextStyle(fontFamily: 'Poppins', fontSize: 10, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
      PieChartSectionData(value: 25, color: AppColors.danger, title: 'Pest\n25%', radius: 90, titleStyle: TextStyle(fontFamily: 'Poppins', fontSize: 10, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
      PieChartSectionData(value: 32, color: AppColors.primary, title: 'Low Yield\n32%', radius: 90, titleStyle: TextStyle(fontFamily: 'Poppins', fontSize: 10, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Risk Distribution',
            subtitle: 'Breakdown of risk factors',
            icon: Icons.pie_chart_rounded,
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SizedBox(
              height: 300,
              child: PieChart(
                PieChartData(
                  sections: risks,
                  centerSpaceRadius: 40,
                  sectionsSpace: 3,
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration:
              BoxDecoration(color: color, borderRadius: AppRadius.chipBR),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
            )),
      ],
    );
  }

  Widget _fieldRow(
      String name, double area, double yield_, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: AppRadius.smallBR,
            ),
            child: Icon(Icons.landscape_rounded, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 13)),
                Text('${area.toStringAsFixed(1)} acres',
                    style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
              ],
            ),
          ),
          Text(
            '${yield_.toStringAsFixed(1)} t',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              color: color,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
