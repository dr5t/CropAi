import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/core/widgets/animated_button.dart';
import 'package:cropai/core/widgets/tractor_loader.dart';

class FarmListScreen extends StatefulWidget {
  const FarmListScreen({super.key});
  @override
  State<FarmListScreen> createState() => _FarmListScreenState();
}

class _FarmListScreenState extends State<FarmListScreen> {
  final _farms = [
    {'name': 'North Field', 'area': '4.5 acres', 'crop': 'Wheat 🌾', 'soil': 'Loamy', 'lat': 20.01, 'lng': 74.12, 'season': 'Rabi', 'color': AppColors.primary},
    {'name': 'South Field', 'area': '2.0 acres', 'crop': 'Rice 🍚', 'soil': 'Clay', 'lat': 19.98, 'lng': 74.10, 'season': 'Kharif', 'color': AppColors.info},
  ];

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('My Farms'),
          leading: BackButton(onPressed: () => context.go('/home')),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: _farms.isEmpty
                    ? _buildEmpty()
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: _farms.length + 1,
                        itemBuilder: (_, i) {
                          if (i == _farms.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.md),
                              child: AnimatedGlassButton(
                                label: 'Add New Farm',
                                icon: Icons.add_location_rounded,
                                onPressed: () => context.go('/farm-setup'),
                              ),
                            );
                          }
                          final f = _farms[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.md),
                            child: HoverGlassCard(
                              onTap: () => context.go('/crop-selection', extra: {'farmId': 'farm_$i'}),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: (f['color'] as Color).withOpacity(0.15),
                                          borderRadius: AppRadius.mediumBR,
                                        ),
                                        child: Icon(Icons.landscape_rounded, color: f['color'] as Color, size: 24),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(f['name'] as String, style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 16, color: Theme.of(context).colorScheme.onSurface)),
                                            Text('${f['area']}  ·  Season: ${f['season']}', style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.edit_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), size: 18),
                                        onPressed: () => context.go('/farm-setup', extra: {'farmId': 'farm_$i'}),
                                      ),
                                    ],
                                  ),
                                  Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), height: 20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      _farmDetail('Crop', f['crop'] as String),
                                      _farmDetail('Soil', f['soil'] as String),
                                      _farmDetail('Location', '${(f['lat'] as double).toStringAsFixed(2)}N'),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  AnimatedGlassButton(
                                    label: 'Predict Yield',
                                    icon: Icons.psychology_rounded,
                                    height: 42,
                                    onPressed: () => context.go('/crop-selection', extra: {'farmId': 'farm_$i'}),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _farmDetail(String label, String value) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 13, color: Theme.of(context).colorScheme.onSurface)),
        Text(label, style: TextStyle(fontFamily: 'Nunito', fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
      ],
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: GlassCard(
        margin: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏡', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text('No Farms Yet', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 20, color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: 8),
            Text('Add your first farm to start predicting crop yields', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
            const SizedBox(height: 24),
            AnimatedGlassButton(label: 'Add Farm', icon: Icons.add_location_rounded, onPressed: () => context.go('/farm-setup')),
          ],
        ),
      ),
    );
  }
}

class FarmSetupScreen extends StatefulWidget {
  final String? existingFarmId;
  const FarmSetupScreen({super.key, this.existingFarmId});
  @override
  State<FarmSetupScreen> createState() => _FarmSetupScreenState();
}

class _FarmSetupScreenState extends State<FarmSetupScreen> {
  final _nameCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  String _season = 'Kharif';
  double _lat = 20.01;
  double _lng = 74.12;
  bool _isLoading = false;
  bool _isFetchingLocation = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _areaCtrl.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied.');
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _lat = position.latitude;
        _lng = position.longitude;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('GPS Location updated successfully!'), backgroundColor: AppColors.success));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to get location: $e'), backgroundColor: AppColors.danger));
      }
    }
    setState(() => _isFetchingLocation = false);
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(widget.existingFarmId != null ? 'Edit Farm' : 'Add New Farm'),
          leading: BackButton(onPressed: () => context.go('/farms')),
        ),
        body: SafeArea(
          child: _isLoading 
          ? const TractorLoader(message: 'Saving Farm Data...') 
          : SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [const Text('🗺️', style: TextStyle(fontSize: 24)), const SizedBox(width: 10), Text('Farm Location', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface))],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ClipRRect(
                        borderRadius: AppRadius.mediumBR,
                        child: Container(
                          height: 200,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.bgDark3, AppColors.bgDark2],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: _isFetchingLocation 
                            ? const TractorLoader(message: 'Finding Satellites...', showPercentage: false)
                            : Stack(
                            children: [
                              Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.location_on_rounded, color: AppColors.danger, size: 40),
                                    const SizedBox(height: 8),
                                    Text('${_lat.toStringAsFixed(4)}°N, ${_lng.toStringAsFixed(4)}°E', style: TextStyle(fontFamily: 'Poppins', color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 12)),
                                  ],
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: GestureDetector(
                                  onTap: _getCurrentLocation,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: AppRadius.smallBR),
                                    child: Icon(Icons.my_location_rounded, color: Theme.of(context).colorScheme.onSurface, size: 18),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Tap location pin or use GPS button to detect  your farm location', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameCtrl,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito'),
                        decoration: const InputDecoration(labelText: 'Farm Name', prefixIcon: Icon(Icons.landscape_rounded, color: AppColors.primary), hintText: 'e.g. North Field'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _areaCtrl,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito'),
                        decoration: const InputDecoration(labelText: 'Farm Area (acres)', prefixIcon: Icon(Icons.straighten_rounded, color: AppColors.primary), hintText: 'e.g. 4.5'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Align(alignment: Alignment.centerLeft, child: Text('Season', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 13))),
                      const SizedBox(height: 8),
                      Row(
                        children: ['Kharif', 'Rabi', 'Zaid'].map((s) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() => _season = s),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: _season == s ? AppColors.primary.withOpacity(0.2) : AppColors.glassWhite,
                                borderRadius: AppRadius.chipBR,
                                border: Border.all(color: _season == s ? AppColors.primary : AppColors.glassBorder),
                              ),
                              child: Text(s, style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: _season == s ? AppColors.primary : Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontWeight: _season == s ? FontWeight.w600 : FontWeight.w400)),
                            ),
                          ),
                        )).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AnimatedGlassButton(
                  label: 'Save Farm & Continue',
                  icon: Icons.save_rounded,
                  isLoading: false,
                  onPressed: () async {
                    setState(() => _isLoading = true);
                    await Future.delayed(const Duration(seconds: 3));
                    if (mounted) context.go('/soil-input', extra: {'farmId': 'new_farm'});
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
