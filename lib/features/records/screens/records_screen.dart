import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});
  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final _records = [
    {'crop': '🌾 Wheat', 'season': 'Rabi 2023', 'yield': '8.3 t', 'profit': '₹1.24L', 'risk': 'Low', 'farm': 'North Field', 'date': 'Nov 2023'},
    {'crop': '🍚 Rice', 'season': 'Kharif 2023', 'yield': '11.2 t', 'profit': '₹1.46L', 'risk': 'Medium', 'farm': 'South Field', 'date': 'Jun 2023'},
    {'crop': '🌽 Maize', 'season': 'Kharif 2022', 'yield': '6.8 t', 'profit': '₹0.80L', 'risk': 'Low', 'farm': 'North Field', 'date': 'Jun 2022'},
    {'crop': '🌾 Wheat', 'season': 'Rabi 2022', 'yield': '7.1 t', 'profit': '₹1.06L', 'risk': 'Low', 'farm': 'North Field', 'date': 'Nov 2022'},
  ];

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Farming Records'),
          leading: BackButton(onPressed: () => context.go('/home')),
          actions: [
            IconButton(icon: const Icon(Icons.filter_list_rounded), onPressed: () {}),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Total Seasons',
                        value: '8',
                        icon: Icons.calendar_month_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'Avg Yield/Acre',
                        value: '2.1',
                        unit: 't',
                        icon: Icons.grass_rounded,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(
                  title: 'Past Predictions & Records',
                  icon: Icons.history_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                ..._records.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: HoverGlassCard(
                        onTap: () {},
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  r['crop'] as String,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  r['date'] as String,
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 12,
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${r['farm']}  ·  ${r['season']}',
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                              ),
                            ),
                            Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12), height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _rec(r['yield'] as String, 'Yield', AppColors.primary),
                                _rec(r['profit'] as String, 'Profit', AppColors.accent),
                                _rec(r['risk'] as String, 'Risk',
                                    r['risk'] == 'Low' ? AppColors.success : AppColors.warning),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rec(String v, String l, Color c) {
    return Column(
      children: [
        Text(v, style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 14, color: c)),
        Text(l, style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
      ],
    );
  }
}
