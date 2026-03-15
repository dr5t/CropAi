import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/theme/theme_provider.dart';
import 'package:cropai/core/l10n/locale_provider.dart';
import 'package:cropai/core/network/offline_mode_provider.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/features/weather/services/weather_service.dart';
import 'package:cropai/core/models/models.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNav = 0;
  bool _hasUnreadAlerts = true;
  String _farmerName = 'Loading...';
  String _farmerInitials = '...';
  String _location = 'Searching...';

  WeatherModel? _currentWeather;
  bool _isLoadingWeather = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchLiveWeather();
  }

  Future<void> _fetchLiveWeather() async {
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

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name') ?? 'Guest User';
    final state = prefs.getString('user_state') ?? 'Unknown State';
    final district = prefs.getString('user_district') ?? 'Unknown District';
    
    String initials = 'GU';
    if (name.isNotEmpty && name != 'Guest User') {
      final parts = name.split(' ');
      if (parts.length > 1) {
        initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else {
        initials = name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
      }
    }

    if (mounted) {
      setState(() {
        _farmerName = name;
        _farmerInitials = initials;
        _location = '$district, $state';
      });
    }
  }

  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning, 🌅';
    if (hour < 17) return 'Good Afternoon, ☀️';
    return 'Good Evening, 🌙';
  }

  final _quickActions = [
    const _QuickAction(
      icon: Icons.add_location_alt_rounded,
      label: 'Add Farm',
      color: AppColors.primary,
      route: '/farm-setup',
    ),
    const _QuickAction(
      icon: Icons.psychology_rounded,
      label: 'Predict Yield',
      color: AppColors.info,
      route: '/crop-selection',
      extra: {'farmId': 'demo'},
    ),
    const _QuickAction(
      icon: Icons.healing_rounded,
      label: 'Crop Health',
      color: Color(0xFFE91E63),
      route: '/crop-health',
    ),
    const _QuickAction(
      icon: Icons.cloud_rounded,
      label: 'Weather',
      color: AppColors.accent,
      route: '/weather',
    ),
    const _QuickAction(
      icon: Icons.bar_chart_rounded,
      label: 'Reports',
      color: AppColors.primaryLight,
      route: '/reports',
    ),
    const _QuickAction(
      icon: Icons.satellite_alt_rounded,
      label: 'Satellite',
      color: Color(0xFF9B59B6),
      route: '/satellite',
    ),
  ];

  final _recentAlerts = [
    {'icon': '🌧️', 'title': 'Heavy Rain Alert', 'time': '2h ago', 'color': AppColors.info, 'severity': 'Medium'},
    {'icon': '🐛', 'title': 'Pest Risk: Brown Planthopper', 'time': '5h ago', 'color': AppColors.warning, 'severity': 'High'},
    {'icon': '🌡️', 'title': 'Heat Wave Warning', 'time': '1d ago', 'color': AppColors.danger, 'severity': 'High'},
  ];

  @override
  Widget build(BuildContext context) {
    final isOffline = context.watch<OfflineModeProvider>().isOffline;
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isOffline)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.2),
                      borderRadius: AppRadius.mediumBR,
                      border: Border.all(color: AppColors.warning.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.wifi_off_rounded, color: AppColors.warning, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Working Offline. Showing cached data.',
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 13,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                _buildHeader(),
                const SizedBox(height: AppSpacing.lg),
                _buildWeatherSummary(),
                const SizedBox(height: AppSpacing.lg),
                _buildQuickActions(),
                const SizedBox(height: AppSpacing.lg),
                _buildMyFarmsSection(),
                const SizedBox(height: AppSpacing.lg),
                _buildRecentAlerts(),
                const SizedBox(height: AppSpacing.lg),
                _buildLastPrediction(),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildHeader() {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getGreeting().tr(context),
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  color: textColor.withOpacity(0.54),
                ),
              ),
              Text(
                _farmerName.tr(context),
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.location_on_rounded, size: 14, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    _location,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      color: textColor.withOpacity(0.54),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Row(
          children: [
            Consumer<LocaleProvider>(
              builder: (context, localeProvider, child) {
                final isHindi = localeProvider.locale.languageCode == 'hi';
                return GestureDetector(
                  onTap: () {
                    localeProvider.setLocale(isHindi ? const Locale('en') : const Locale('hi'));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: AppRadius.mediumBR,
                      border: Border.all(color: (Theme.of(context).cardTheme.shape as RoundedRectangleBorder).side.color),
                    ),
                    child: Text(
                      isHindi ? 'HI' : 'EN',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              },
            ),
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return GestureDetector(
                  onTap: () => themeProvider.toggleTheme(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: AppRadius.mediumBR,
                      border: Border.all(color: (Theme.of(context).cardTheme.shape as RoundedRectangleBorder).side.color),
                    ),
                    child: Icon(
                      themeProvider.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                      color: textColor,
                      size: 22,
                    ),
                  ),
                );
              },
            ),
            GestureDetector(
              onTap: () {
                setState(() => _hasUnreadAlerts = false);
                context.go('/alerts');
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.glassWhite,
                  borderRadius: AppRadius.mediumBR,
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Stack(
                  children: [
                    Icon(Icons.notifications_rounded, color: Theme.of(context).colorScheme.onSurface, size: 22),
                    if (_hasUnreadAlerts)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => context.go('/profile'),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: AppRadius.mediumBR,
                ),
                child: Center(
                  child: Text(_farmerInitials,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 14,
                      )),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeatherSummary() {
    if (_isLoadingWeather) {
      return const GlassCard(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
        ),
      );
    }

    final w = _currentWeather ?? WeatherModel.demo();
    final temp = w.temperature.toStringAsFixed(1);
    final isNight = DateTime.now().hour > 18 || DateTime.now().hour < 6;
    
    // Convert OpenWeather Map icon code to emoji loosely
    String emoji = '⛅';
    if (w.condition.toLowerCase().contains('rain')) emoji = '🌧️';
    if (w.condition.toLowerCase().contains('clear')) emoji = isNight ? '🌙' : '☀️';
    if (w.condition.toLowerCase().contains('cloud')) emoji = isNight ? '☁️' : '⛅';
    if (w.condition.toLowerCase().contains('storm')) emoji = '⛈️';

    return GlassCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.info.withOpacity(0.2),
          AppColors.primary.withOpacity(0.1),
        ],
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 52)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$temp°C · ${w.condition}',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Text(
                  '$_location · Updated just now',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _weatherChip('💧 ${w.humidity.toInt()}%', 'Humidity'),
                    _weatherChip('🌬️ ${w.windSpeed.toInt()} km/h', 'Wind'),
                    _weatherChip('🌧️ ${w.rainfall} mm', 'Rain'),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => context.go('/weather'),
            icon: Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
          ),
        ],
      ),
    );
  }

  Widget _weatherChip(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
        borderRadius: AppRadius.chipBR,
      ),
      child: Text(
        value,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 11,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Quick Actions'.tr(context),
          icon: Icons.bolt_rounded,
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _quickActions.map((action) {
              return GestureDetector(
                onTap: () => context.go(action.route, extra: action.extra),
                child: Container(
                  width: 72,
                  margin: const EdgeInsets.only(right: 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: action.color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: action.color.withOpacity(0.25),
                          ),
                        ),
                        child: Icon(action.icon, color: action.color, size: 22),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        action.label.tr(context),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMyFarmsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'My Farms'.tr(context),
          icon: Icons.grass_rounded,
          actionLabel: 'View All',
          onAction: () => context.go('/farms'),
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _farmCard('North Field', '4.5 acres', 'wheat', '🌾', AppColors.primary),
              const SizedBox(width: 12),
              _farmCard('South Field', '2.0 acres', 'rice', '🍚', AppColors.info),
              const SizedBox(width: 12),
              _addFarmCard(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _farmCard(String name, String area, String crop, String emoji, Color color) {
    return GestureDetector(
      onTap: () => context.go('/crop-selection', extra: {'farmId': 'farm_$name'}),
      child: Container(
        width: 76,
        margin: const EdgeInsets.only(right: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.25)),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Text(
              area,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 9,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addFarmCard() {
    return GestureDetector(
      onTap: () => context.go('/farm-setup'),
      child: Container(
        width: 76,
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.glassWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 26),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add Farm',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentAlerts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recent Alerts'.tr(context),
          icon: Icons.warning_amber_rounded,
          actionLabel: 'See All',
          onAction: () => context.go('/alerts'),
        ),
        const SizedBox(height: AppSpacing.sm),
        ..._recentAlerts.map((alert) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (alert['color'] as Color).withOpacity(0.15),
                        borderRadius: AppRadius.mediumBR,
                      ),
                      child: Text(alert['icon'] as String,
                          style: const TextStyle(fontSize: 20)),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alert['title'] as String,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            alert['time'] as String,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 11,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: (alert['color'] as Color).withOpacity(0.15),
                        borderRadius: AppRadius.chipBR,
                      ),
                      child: Text(
                        alert['severity'] as String,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: alert['color'] as Color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildLastPrediction() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Latest Prediction',
          icon: Icons.auto_awesome_rounded,
        ),
        const SizedBox(height: AppSpacing.sm),
        HoverGlassCard(
          onTap: () => context.go('/prediction',
              extra: {'farmId': 'demo', 'cropId': 'wheat', 'cropName': 'Wheat'}),
          child: Column(
            children: [
              Row(
                children: [
                  const Text('🌾', style: TextStyle(fontSize: 36)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Wheat · North Field',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'Predicted Yesterday',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), size: 20),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  _predictionStat('8.3 tons', 'Expected Yield',
                      AppColors.primary),
                  _divider(),
                  _predictionStat('₹1.08L', 'Est. Profit',
                      AppColors.accent),
                  _divider(),
                  _predictionStat('Low', 'Risk Level',
                      AppColors.success),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _predictionStat(String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 10,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 40,
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      const _NavItem(Icons.home_rounded, 'Home', '/home'),
      const _NavItem(Icons.grass_rounded, 'Farms', '/farms'),
      const _NavItem(Icons.psychology_rounded, 'Predict', '/crop-selection'),
      const _NavItem(Icons.history_rounded, 'Records', '/records'),
      const _NavItem(Icons.person_rounded, 'Profile', '/profile'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgDark2,
        border: Border(top: BorderSide(color: AppColors.glassBorder)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.asMap().entries.map((e) {
              final i = e.key;
              final item = e.value;
              final isSelected = _selectedNav == i;
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedNav = i);
                  context.go(item.route,
                      extra: item.route == '/crop-selection'
                          ? {'farmId': 'demo'}
                          : null);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: AppRadius.chipBR,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        color: isSelected
                            ? AppColors.primary
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                        size: 22,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected
                              ? AppColors.primary
                              : Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final String route;
  final Map<String, dynamic>? extra;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.route,
    this.extra,
  });
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;
  const _NavItem(this.icon, this.label, this.route);
}


