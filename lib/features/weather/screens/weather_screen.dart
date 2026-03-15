import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cropai/features/weather/services/weather_service.dart';
import 'package:cropai/core/models/models.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _touchedIndex = -1;
  final _monthlyRain = [
    45.0, 30.0, 20.0, 15.0, 60.0, 120.0,
    180.0, 160.0, 110.0, 70.0, 30.0, 25.0
  ];
  final _months = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];

  final _forecast = [
    {'day': 'Today', 'high': 28, 'low': 20, 'icon': '⛅', 'rain': 0},
    {'day': 'Tue', 'high': 30, 'low': 22, 'icon': '☀️', 'rain': 0},
    {'day': 'Wed', 'high': 26, 'low': 19, 'icon': '🌧️', 'rain': 12},
    {'day': 'Thu', 'high': 24, 'low': 18, 'icon': '🌦️', 'rain': 6},
    {'day': 'Fri', 'high': 27, 'low': 20, 'icon': '⛅', 'rain': 0},
    {'day': 'Sat', 'high': 31, 'low': 23, 'icon': '☀️', 'rain': 0},
    {'day': 'Sun', 'high': 29, 'low': 21, 'icon': '⛅', 'rain': 2},
  ];

  WeatherModel? _currentWeather;
  bool _isLoadingWeather = true;
  String _location = 'Searching...';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _loadLocationAndWeather();
  }

  Future<void> _loadLocationAndWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final state = prefs.getString('user_state') ?? 'Unknown State';
    final district = prefs.getString('user_district') ?? 'Unknown District';
    
    if (mounted) {
      setState(() {
        _location = '$district, $state';
      });
    }

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (!serviceEnabled || permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
      }

      double lat = 20.0;
      double lon = 78.0;

      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition();
        lat = position.latitude;
        lon = position.longitude;
      }

      final weather = await WeatherService.instance.getCurrentWeather(latitude: lat, longitude: lon);
      if (mounted) {
        setState(() {
          _currentWeather = weather;
          _isLoadingWeather = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentWeather = WeatherModel.demo();
          _isLoadingWeather = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Weather & Climate'),
          leading: BackButton(onPressed: () => context.go('/home')),
          bottom: TabBar(
            controller: _tabCtrl,
            labelColor: AppColors.primary,
            unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
            indicatorColor: AppColors.primary,
            labelStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 13),
            tabs: const [
              Tab(text: 'Current & Forecast'),
              Tab(text: 'Historical'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabCtrl,
          children: [_buildForecastTab(), _buildHistoricalTab()],
        ),
      ),
    );
  }

  Widget _buildForecastTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          _buildCurrentCard(),
          const SizedBox(height: AppSpacing.md),
          _buildAirQuality(),
          const SizedBox(height: AppSpacing.md),
          _buildForecastRow(),
        ],
      ),
    );
  }

  Widget _buildCurrentCard() {
    if (_isLoadingWeather) {
      return const GlassCard(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
        ),
      );
    }
    final weather = _currentWeather ?? WeatherModel.demo();
    final isNight = DateTime.now().hour > 18 || DateTime.now().hour < 6;
    
    String emoji = '⛅';
    if (weather.condition.toLowerCase().contains('rain')) emoji = '🌧️';
    if (weather.condition.toLowerCase().contains('clear')) emoji = isNight ? '🌙' : '☀️';
    if (weather.condition.toLowerCase().contains('cloud')) emoji = isNight ? '☁️' : '⛅';
    if (weather.condition.toLowerCase().contains('storm')) emoji = '⛈️';
    
    return GlassCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.info.withOpacity(0.25),
          AppColors.primary.withOpacity(0.1),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${weather.temperature.toStringAsFixed(1)}°C',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 56,
                        fontWeight: FontWeight.w300,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      weather.condition,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      _location,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                      ),
                    ),
                  ],
                ),
              ),
              Text(emoji, style: const TextStyle(fontSize: 72)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12)),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _weatherDetail('💧', '${weather.humidity}%', 'Humidity'),
              _weatherDetail('🌬️', '${weather.windSpeed.toStringAsFixed(1)} km/h', 'Wind'),
              _weatherDetail('🌡️', '${(weather.temperature + 2).toStringAsFixed(1)}°C', 'Feels like'),
              _weatherDetail('🌧️', '${weather.rainfall.toStringAsFixed(1)}mm', 'Rain today'),
              _weatherDetail('☀️', '6', 'UV Index'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weatherDetail(String icon, String value, String label) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            )),
        Text(label,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 10,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
            )),
      ],
    );
  }

  Widget _buildAirQuality() {
    return GlassCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Farming Suitability',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                _suitabilityBar('Field Work', 0.85, AppColors.success),
                _suitabilityBar('Spraying', 0.6, AppColors.warning),
                _suitabilityBar('Irrigation', 0.9, AppColors.success),
                _suitabilityBar('Harvesting', 0.95, AppColors.success),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _suitabilityBar(String label, double val, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: AppRadius.chipBR,
              child: LinearProgressIndicator(
                value: val,
                backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${(val * 100).toInt()}%',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForecastRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: '7-Day Forecast',
          icon: Icons.calendar_month_rounded,
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _forecast.map((f) {
              final hasRain = (f['rain'] as int) > 0;
              return GlassCard(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                child: Column(
                  children: [
                    Text(
                      f['day'] as String,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(f['icon'] as String,
                        style: const TextStyle(fontSize: 28)),
                    const SizedBox(height: 10),
                    Text(
                      '${f['high']}°',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      '${f['low']}°',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                      ),
                    ),
                    if (hasRain) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${f['rain']}mm',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 10,
                          color: AppColors.info,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoricalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Annual Rainfall Pattern',
            subtitle: 'Historical monthly rainfall (mm)',
            icon: Icons.water_drop_rounded,
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SizedBox(
              height: 240,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 220,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => AppColors.bgDark2,
                      getTooltipItem: (g, _, r, __) => BarTooltipItem(
                        '${r.toY.toInt()}mm',
                        const TextStyle(
                          color: AppColors.info,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    touchCallback: (e, r) => setState(() =>
                        _touchedIndex =
                            r?.spot?.touchedBarGroupIndex ?? -1),
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) => Text(
                          _months[v.toInt()],
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                          ),
                        ),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 9,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24),
                          ),
                        ),
                      ),
                    ),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    getDrawingHorizontalLine: (_) => FlLine(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), strokeWidth: 1),
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: _monthlyRain.asMap().entries.map((e) {
                    final isTouched = e.key == _touchedIndex;
                    return BarChartGroupData(
                      x: e.key,
                      barRods: [
                        BarChartRodData(
                          toY: e.value,
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              AppColors.info.withOpacity(0.5),
                              isTouched
                                  ? AppColors.info
                                  : AppColors.info.withOpacity(0.8),
                            ],
                          ),
                          width: 18,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Annual Summary',
                  icon: Icons.summarize_rounded,
                ),
                SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    StatCard(
                      title: 'Total Rainfall',
                      value: '865',
                      unit: 'mm',
                      icon: Icons.water_rounded,
                      color: AppColors.info,
                    ),
                    SizedBox(width: 12),
                    StatCard(
                      title: 'Avg Temp',
                      value: '27.3',
                      unit: '°C',
                      icon: Icons.thermostat_rounded,
                      color: AppColors.warning,
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    StatCard(
                      title: 'Rainy Days',
                      value: '74',
                      unit: 'days',
                      icon: Icons.grain_rounded,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 12),
                    StatCard(
                      title: 'Dry Days',
                      value: '291',
                      unit: 'days',
                      icon: Icons.wb_sunny_rounded,
                      color: AppColors.accent,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
