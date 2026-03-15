import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:fl_chart/fl_chart.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/core/widgets/tractor_loader.dart';
import 'package:cropai/features/satellite/services/satellite_service.dart';

class SatelliteScreen extends StatefulWidget {
  const SatelliteScreen({super.key});
  @override
  State<SatelliteScreen> createState() => _SatelliteScreenState();
}

class _SatelliteScreenState extends State<SatelliteScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _selectedLayer = 'NDVI';
  final _layers = ['NDVI', 'Moisture', 'Flood', 'Temperature'];

  bool _isLoading = true;
  Position? _position;
  SatelliteAnalysis? _analysis;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _fetchData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      double lat = 20.5, lon = 78.9; 
      if (perm == LocationPermission.whileInUse ||
          perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
        );
        lat = pos.latitude;
        lon = pos.longitude;
        if (mounted) setState(() => _position = pos);
      }

      final analysis = await SatelliteService.instance.fetchFullAnalysis(
        lat: lat,
        lon: lon,
      );

      if (mounted) {
        setState(() {
          _analysis = analysis;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Color _layerColor(String layer) {
    switch (layer) {
      case 'NDVI':
        return AppColors.success;
      case 'Moisture':
        return AppColors.info;
      case 'Flood':
        return AppColors.danger;
      case 'Temperature':
        return AppColors.warning;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Satellite Analysis'),
              if (_analysis != null)
                Text(
                  _analysis!.locationName,
                  style: TextStyle(
                      fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontFamily: 'Nunito'),
                ),
            ],
          ),
          leading: BackButton(onPressed: () => context.go('/home')),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _fetchData,
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
            labelStyle: const TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 10),
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: const [
              Tab(text: '🗺️ Field Map', icon: Icon(Icons.map_rounded, size: 16)),
              Tab(text: '🌿 Crops', icon: Icon(Icons.grass_rounded, size: 16)),
              Tab(text: '💧 Environment', icon: Icon(Icons.water_drop_rounded, size: 16)),
              Tab(text: '📊 Land & Yield', icon: Icon(Icons.analytics_rounded, size: 16)),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(
                child: TractorLoader(
                    message: 'Fetching satellite & soil data...'))
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildFieldMapTab(),
                  _buildCropIntelTab(),
                  _buildEnvironmentTab(),
                  _buildLandYieldTab(),
                ],
              ),
      ),
    );
  }

  Widget _buildFieldMapTab() {
    final lat = _position?.latitude ?? 20.5;
    final lon = _position?.longitude ?? 78.9;
    final analysis = _analysis;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _layers.map((l) {
                final sel = _selectedLayer == l;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedLayer = l),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: sel
                            ? _layerColor(l).withOpacity(0.2)
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                        borderRadius: AppRadius.chipBR,
                        border: Border.all(
                          color: sel ? _layerColor(l) : Theme.of(context).colorScheme.onSurface.withOpacity(0.24),
                        ),
                      ),
                      child: Text(
                        l,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                          color: sel ? _layerColor(l) : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: AppRadius.cardBR,
              child: Stack(
                children: [
                  SizedBox(
                    height: 300,
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: latlong.LatLng(lat, lon),
                        initialZoom: 13,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.cropai',
                        ),
                        PolygonLayer<Object>(
                          polygons: [
                            Polygon(
                              points: [
                                latlong.LatLng(lat + 0.015, lon - 0.015),
                                latlong.LatLng(lat + 0.015, lon + 0.015),
                                latlong.LatLng(lat - 0.015, lon + 0.015),
                                latlong.LatLng(lat - 0.015, lon - 0.015),
                              ],
                              color: _layerColor(_selectedLayer).withOpacity(0.35),
                              borderColor: _layerColor(_selectedLayer),
                              borderStrokeWidth: 2,
                            ),
                          ],
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: latlong.LatLng(lat, lon),
                              width: 50,
                              height: 50,
                              child: const Icon(Icons.my_location_rounded,
                                  color: AppColors.danger, size: 32),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.65),
                        borderRadius: AppRadius.chipBR,
                      ),
                      child: Text(
                        '$_selectedLayer Layer · ${analysis?.locationName ?? 'GPS'}',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 10,
                            fontFamily: 'Poppins'),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: _fetchData,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: AppRadius.smallBR,
                        ),
                        child: Icon(Icons.my_location_rounded,
                            color: Theme.of(context).colorScheme.onSurface, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_selectedLayer == 'NDVI') _buildNdviLegend(),
          if (analysis != null) ...[
            const SizedBox(height: AppSpacing.md),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Layer Summary', icon: Icons.info_rounded),
                  const SizedBox(height: AppSpacing.sm),
                  _layerSummaryRow(analysis),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNdviLegend() {
    final items = [
      {'label': 'Healthy Vegetation', 'range': '0.6 – 1.0', 'color': AppColors.success},
      {'label': 'Moderate Vegetation', 'range': '0.3 – 0.6', 'color': AppColors.primary},
      {'label': 'Sparse Vegetation', 'range': '0.1 – 0.3', 'color': AppColors.warning},
      {'label': 'Bare Soil / Water', 'range': '< 0.1', 'color': AppColors.danger},
    ];

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'NDVI Legend',
            subtitle: 'Vegetation Index Scale',
            icon: Icons.palette_rounded,
          ),
          const SizedBox(height: AppSpacing.sm),
          ...items.map((d) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: d['color'] as Color,
                        borderRadius: AppRadius.chipBR,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(d['label'] as String,
                          style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
                    ),
                    Text(d['range'] as String,
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: d['color'] as Color)),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _layerSummaryRow(SatelliteAnalysis analysis) {
    switch (_selectedLayer) {
      case 'Moisture':
        return _infoRow('💧', 'Soil Moisture',
            '${analysis.soil.soilMoisturePercent.toStringAsFixed(1)}% — ${analysis.soil.moistureStatus}',
            AppColors.info);
      case 'Flood':
        return _infoRow('🌊', 'Flood Risk',
            'Precipitation: ${analysis.soil.precipitation} mm — ${analysis.soil.floodLevel} Risk',
            AppColors.danger);
      case 'Temperature':
        return _infoRow('🌡️', 'Surface Temp',
            '${analysis.nasa.surfaceTemp.toStringAsFixed(1)}°C (soil: ${analysis.soil.soilTemp.toStringAsFixed(1)}°C)',
            AppColors.warning);
      default: 
        return _infoRow('🌿', 'NDVI Score',
            '${analysis.ndvi.toStringAsFixed(3)} — ${analysis.cropHealthLabel}',
            AppColors.success);
    }
  }

  Widget _infoRow(String emoji, String label, String value, Color color) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface)),
              Text(value,
                  style: TextStyle(
                      fontFamily: 'Nunito', fontSize: 12, color: color)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCropIntelTab() {
    final a = _analysis;
    if (a == null) return const Center(child: Text('Loading...'));
    final stage = a.growthStage(DateTime.now().month);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCard(
            gradient: LinearGradient(
              colors: [
                AppColors.success.withOpacity(0.2),
                AppColors.primary.withOpacity(0.1),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Vegetation Index (NDVI)',
                  subtitle: 'NDVI = (NIR − Red) / (NIR + Red)',
                  icon: Icons.spa_rounded,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    _bigValue(a.ndvi.toStringAsFixed(3), 'NDVI Score', AppColors.success),
                    const SizedBox(width: 20),
                    _bigValue('${a.cropHealthScore.toStringAsFixed(0)}%', 'Health', AppColors.primary),
                    const SizedBox(width: 20),
                    _bigValue(a.cropHealthLabel, 'Status', AppColors.accent),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ClipRRect(
                  borderRadius: AppRadius.chipBR,
                  child: LinearProgressIndicator(
                    value: a.ndvi.clamp(0.0, 1.0),
                    minHeight: 10,
                    backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                    valueColor:
                        AlwaysStoppedAnimation<Color>(_ndviColor(a.ndvi)),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0.0', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), fontSize: 10)),
                    Text('0.5', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), fontSize: 10)),
                    Text('1.0', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), fontSize: 10)),
                  ],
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
                  title: 'Crop Growth Stage',
                  icon: Icons.trending_up_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                _stageChip(stage),
                const SizedBox(height: AppSpacing.sm),
                _growthTimeline(a.ndvi),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Crop Health Monitoring',
                  icon: Icons.health_and_safety_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                _healthBarRow('Leaf Greenness', (a.ndvi * 100).clamp(0, 100), AppColors.success),
                _healthBarRow('Stress Level', (100 - a.cropHealthScore).clamp(0, 100), AppColors.danger),
                _healthBarRow('Photosynthesis Rate', (a.nasa.solarRadiation / 30 * 100).clamp(0, 100), AppColors.accent),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            gradient: LinearGradient(
              colors: [
                (a.pestRisk.startsWith('High') ? AppColors.danger : AppColors.warning).withOpacity(0.15),
                Colors.transparent,
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Pest & Disease Risk Detection',
                  icon: Icons.bug_report_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(
                      a.pestRisk.startsWith('High')
                          ? Icons.warning_rounded
                          : Icons.check_circle_rounded,
                      color: a.pestRisk.startsWith('High')
                          ? AppColors.danger
                          : AppColors.success,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Risk Level: ${a.pestRisk.split(' ')[0]}',
                              style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).colorScheme.onSurface,
                                  fontSize: 14)),
                          Text(a.pestRisk,
                              style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 12,
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _factorRow('Humidity', '${a.nasa.relativeHumidity.toStringAsFixed(0)}%',
                    a.nasa.relativeHumidity > 75),
                _factorRow('NDVI Stress', a.ndvi < 0.5 ? 'Detected ⚠️' : 'Normal ✅',
                    a.ndvi < 0.5),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _ndviColor(double ndvi) {
    if (ndvi >= 0.6) return AppColors.success;
    if (ndvi >= 0.3) return AppColors.primary;
    if (ndvi >= 0.1) return AppColors.warning;
    return AppColors.danger;
  }

  Widget _bigValue(String value, String label, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color)),
          Text(label,
              style: TextStyle(
                  fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
        ],
      ),
    );
  }

  Widget _stageChip(String stage) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.15),
        borderRadius: AppRadius.mediumBR,
        border: Border.all(color: AppColors.accent.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.eco_rounded, color: AppColors.accent, size: 18),
          const SizedBox(width: 8),
          Text(stage,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                  fontSize: 13)),
        ],
      ),
    );
  }

  Widget _growthTimeline(double ndvi) {
    final stages = [
      'Pre-Sowing',
      'Seedling',
      'Vegetative',
      'Flowering',
      'Harvest',
    ];
    int active = 0;
    if (ndvi >= 0.7) {
      active = 4;
    } else if (ndvi >= 0.5) active = 3;
    else if (ndvi >= 0.35) active = 2;
    else if (ndvi >= 0.15) active = 1;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(stages.length, (i) {
        final done = i <= active;
        return Expanded(
          child: Column(
            children: [
              Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: done ? AppColors.success : Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                  borderRadius: AppRadius.chipBR,
                ),
              ),
              const SizedBox(height: 4),
              Text(stages[i],
                  style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 9,
                      color: done ? AppColors.success : Theme.of(context).colorScheme.onSurface.withOpacity(0.38)),
                  textAlign: TextAlign.center),
            ],
          ),
        );
      }),
    );
  }

  Widget _healthBarRow(String label, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: TextStyle(
                      fontFamily: 'Nunito', fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
              Text('${value.toStringAsFixed(0)}%',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: AppRadius.chipBR,
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 7,
              backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _factorRow(String label, String value, bool isAlert) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            isAlert ? Icons.circle : Icons.circle_outlined,
            size: 8,
            color: isAlert ? AppColors.danger : AppColors.success,
          ),
          const SizedBox(width: 8),
          Text('$label: ',
              style: TextStyle(
                  fontFamily: 'Nunito', fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
          Text(value,
              style: TextStyle(
                  fontFamily: 'Nunito', fontSize: 12, color: Theme.of(context).colorScheme.onSurface)),
        ],
      ),
    );
  }

  Widget _buildEnvironmentTab() {
    final a = _analysis;
    if (a == null) return const Center(child: Text('Loading...'));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCard(
            gradient: LinearGradient(
              colors: [AppColors.info.withOpacity(0.2), Colors.transparent],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Soil Moisture Detection',
                  subtitle: 'via Open-Meteo API',
                  icon: Icons.water_drop_rounded,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    _bigValue(
                        '${a.soil.soilMoisturePercent.toStringAsFixed(1)}%',
                        'Moisture',
                        AppColors.info),
                    const SizedBox(width: 20),
                    _bigValue('${a.soil.soilTemp.toStringAsFixed(1)}°C',
                        'Soil Temp', AppColors.warning),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: AppRadius.mediumBR,
                  ),
                  child: Text(
                    '💡 ${a.soil.moistureStatus}',
                    style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        color: AppColors.info),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _alertCard(
            icon: '☀️',
            title: 'Drought Detection',
            status: a.soil.droughtLevel,
            isAlert: a.soil.isDroughtRisk,
            details: [
              'Soil Moisture: ${a.soil.soilMoisturePercent.toStringAsFixed(1)}%',
              'Drought Threshold: < 20%',
              'Evapotranspiration: ${a.nasa.evapotranspiration.toStringAsFixed(1)} mm/day',
              a.soil.isDroughtRisk
                  ? '⚠️ Irrigate immediately — crops at risk'
                  : '✅ Moisture levels are within safe range',
            ],
            alertColor: AppColors.warning,
          ),
          const SizedBox(height: AppSpacing.md),
          _alertCard(
            icon: '🌊',
            title: 'Flood & Waterlogging Risk',
            status: '${a.soil.floodLevel} Risk',
            isAlert: a.soil.isFloodRisk,
            details: [
              'Precipitation: ${a.soil.precipitation.toStringAsFixed(1)} mm',
              'Flood Threshold: > 40 mm',
              'Wind Speed: ${a.soil.windspeed.toStringAsFixed(0)} km/h',
              a.soil.isFloodRisk
                  ? '⚠️ Waterlogging risk — check drainage channels'
                  : '✅ Precipitation within normal range',
            ],
            alertColor: AppColors.info,
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Solar & UV Index',
                  subtitle: 'via NASA POWER',
                  icon: Icons.wb_sunny_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    _bigValue(a.soil.uvIndex.toStringAsFixed(1),
                        'UV Index', AppColors.warning),
                    const SizedBox(width: 20),
                    _bigValue('${a.nasa.solarRadiation.toStringAsFixed(1)} W/m²',
                        'Solar Rad', AppColors.accent),
                    const SizedBox(width: 20),
                    _bigValue('${a.nasa.relativeHumidity.toStringAsFixed(0)}%',
                        'Humidity', AppColors.info),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _healthBarRow('UV Intensity', (a.soil.uvIndex / 11 * 100).clamp(0, 100), AppColors.warning),
                _healthBarRow('Solar Activity', (a.nasa.solarRadiation / 30 * 100).clamp(0, 100), AppColors.accent),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _alertCard({
    required String icon,
    required String title,
    required String status,
    required bool isAlert,
    required List<String> details,
    required Color alertColor,
  }) {
    return GlassCard(
      gradient: LinearGradient(
        colors: [
          (isAlert ? alertColor : AppColors.success).withOpacity(0.15),
          Colors.transparent,
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: title,
            icon: isAlert ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
            subtitle: status,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: details
                      .map((d) => Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(d,
                                style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 12,
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLandYieldTab() {
    final a = _analysis;
    if (a == null) return const Center(child: Text('Loading...'));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Land Use & Crop Area',
                  icon: Icons.landscape_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 160,
                  child: PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(
                          value: a.ndvi > 0.5 ? 78 : a.ndvi > 0.3 ? 52 : 28,
                          color: AppColors.success,
                          title: 'Active\nCrop',
                          radius: 55,
                          titleStyle: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface),
                        ),
                        PieChartSectionData(
                          value: a.ndvi > 0.5 ? 15 : a.ndvi > 0.3 ? 30 : 50,
                          color: AppColors.warning,
                          title: 'Sparse',
                          radius: 50,
                          titleStyle: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface),
                        ),
                        PieChartSectionData(
                          value: a.ndvi > 0.5 ? 7 : a.ndvi > 0.3 ? 18 : 22,
                          color: AppColors.danger,
                          title: 'Bare',
                          radius: 45,
                          titleStyle: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface),
                        ),
                      ],
                      centerSpaceRadius: 30,
                      sectionsSpace: 2,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  a.cultivatedAreaEst,
                  style: TextStyle(
                      fontFamily: 'Nunito', fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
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
                  title: 'Suitable Crops for This Field',
                  subtitle: 'Based on soil moisture + NDVI data',
                  icon: Icons.eco_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: a.suitableCrops.map((crop) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.15),
                        borderRadius: AppRadius.chipBR,
                        border: Border.all(
                            color: AppColors.success.withOpacity(0.4)),
                      ),
                      child: Text(crop,
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.success)),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withOpacity(0.2),
                AppColors.accent.withOpacity(0.1),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Satellite → AI Yield Integration',
                  subtitle: 'How satellite data improves prediction accuracy',
                  icon: Icons.psychology_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                _yieldFactorRow('NDVI Score', a.ndvi.toStringAsFixed(3),
                    '${(a.ndvi * 100).toStringAsFixed(0)}% confidence boost'),
                _yieldFactorRow('Soil Moisture',
                    '${a.soil.soilMoisturePercent.toStringAsFixed(0)}%',
                    a.soil.moistureStatus),
                _yieldFactorRow('Evapotranspiration',
                    '${a.nasa.evapotranspiration.toStringAsFixed(1)} mm/day',
                    'Crop water demand factored'),
                _yieldFactorRow('Solar Radiation',
                    '${a.nasa.solarRadiation.toStringAsFixed(1)} W/m²',
                    'Photosynthesis capacity estimated'),
                const SizedBox(height: AppSpacing.sm),
                ElevatedButton.icon(
                  onPressed: () => context.go('/crop-selection', extra: {
                    'ndvi': a.ndvi,
                    'soilMoisture': a.soil.soilMoisturePercent,
                  }),
                  icon: const Icon(Icons.agriculture_rounded, size: 18),
                  label: const Text('Run AI Yield Prediction with Satellite Data'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                    textStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 12),
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.mediumBR),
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
                  title: 'Remote Field Monitoring',
                  subtitle: 'Monitor without visiting the farm',
                  icon: Icons.satellite_alt_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                _monitorRow('📡', 'Location Synced', a.locationName),
                _monitorRow('🌿', 'Vegetation', '${a.cropHealthLabel} — NDVI ${a.ndvi.toStringAsFixed(2)}'),
                _monitorRow('💧', 'Irrigation Status', a.soil.moistureStatus),
                _monitorRow('☀️', 'Drought Risk', a.soil.droughtLevel),
                _monitorRow('🌊', 'Flood Risk', a.soil.floodLevel),
                _monitorRow('🐛', 'Pest Risk', a.pestRisk.split(' ')[0]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _yieldFactorRow(String label, String value, String note) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 5),
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('$label: ',
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface)),
                    Text(value,
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: AppColors.accent,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
                Text(note,
                    style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _monitorRow(String emoji, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          SizedBox(
            width: 140,
            child: Text(label,
                style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface)),
          ),
        ],
      ),
    );
  }
}
