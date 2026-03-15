import 'dart:convert';
import 'package:http/http.dart' as http;

/// Data returned from Open-Meteo soil & weather
class SoilWeatherData {
  final double soilMoisture;   // 0–1 fraction
  final double soilTemp;       // °C
  final double precipitation;  // mm/day
  final double windspeed;      // km/h
  final int weatherCode;       // WMO code
  final double uvIndex;

  const SoilWeatherData({
    required this.soilMoisture,
    required this.soilTemp,
    required this.precipitation,
    required this.windspeed,
    required this.weatherCode,
    required this.uvIndex,
  });

  /// Soil moisture as percentage
  double get soilMoisturePercent => (soilMoisture * 100).clamp(0, 100);

  bool get isDroughtRisk => soilMoisturePercent < 20;
  bool get isFloodRisk => precipitation > 40;
  String get moistureStatus {
    if (soilMoisturePercent < 15) return 'Critical — Very Dry';
    if (soilMoisturePercent < 30) return 'Low — Irrigation Needed';
    if (soilMoisturePercent < 55) return 'Optimal';
    if (soilMoisturePercent < 75) return 'High — Reduce Irrigation';
    return 'Saturated — Waterlogging Risk';
  }

  String get droughtLevel {
    if (soilMoisturePercent < 10) return 'Severe';
    if (soilMoisturePercent < 20) return 'Moderate';
    if (soilMoisturePercent < 30) return 'Mild';
    return 'None';
  }

  String get floodLevel {
    if (precipitation > 80) return 'Extreme';
    if (precipitation > 50) return 'High';
    if (precipitation > 25) return 'Moderate';
    return 'Low';
  }
}

/// NASA POWER summary metrics
class NasaPowerData {
  final double solarRadiation;  // W/m²
  final double surfaceTemp;     // °C
  final double relativeHumidity;
  final double evapotranspiration; // mm/day

  const NasaPowerData({
    required this.solarRadiation,
    required this.surfaceTemp,
    required this.relativeHumidity,
    required this.evapotranspiration,
  });
}

/// Combined satellite analysis result
class SatelliteAnalysis {
  final double ndvi;
  final SoilWeatherData soil;
  final NasaPowerData nasa;
  final String locationName;

  const SatelliteAnalysis({
    required this.ndvi,
    required this.soil,
    required this.nasa,
    required this.locationName,
  });

  /// NDVI-based crop health score 0–100
  double get cropHealthScore {
    if (ndvi >= 0.7) return 92 + ((ndvi - 0.7) / 0.3) * 8;
    if (ndvi >= 0.5) return 70 + ((ndvi - 0.5) / 0.2) * 22;
    if (ndvi >= 0.3) return 45 + ((ndvi - 0.3) / 0.2) * 25;
    if (ndvi >= 0.1) return 20 + ((ndvi - 0.1) / 0.2) * 25;
    return (ndvi / 0.1) * 20;
  }

  String get cropHealthLabel {
    final s = cropHealthScore;
    if (s >= 85) return 'Excellent';
    if (s >= 70) return 'Good';
    if (s >= 50) return 'Moderate';
    if (s >= 30) return 'Poor';
    return 'Critical';
  }

  /// Growth stage based on NDVI + current month
  String growthStage(int month) {
    // India: Kharif (Jun-Nov), Rabi (Nov-Apr)
    if (ndvi < 0.2) {
      return 'Bare / Pre-Sowing';
    } else if (ndvi < 0.4) {
      return 'Germination / Seedling';
    } else if (ndvi < 0.6) {
      return month >= 6 && month <= 8 ? 'Vegetative Growth' : 'Early Growth';
    } else if (ndvi < 0.75) {
      return 'Flowering / Reproductive';
    } else {
      return 'Maturity / Harvest Ready';
    }
  }

  /// Pest/disease risk based on NDVI + humidity
  String get pestRisk {
    if (nasa.relativeHumidity > 75 && ndvi < 0.5) return 'High — Favorable for Fungal Disease';
    if (nasa.relativeHumidity > 60 && ndvi < 0.6) return 'Moderate — Monitor Closely';
    return 'Low';
  }

  /// Suitable crops based on NDVI + soil moisture
  List<String> get suitableCrops {
    final moist = soil.soilMoisturePercent;
    if (moist > 60) return ['Rice 🌾', 'Sugarcane 🎋', 'Jute'];
    if (moist > 40) return ['Wheat 🌾', 'Maize 🌽', 'Soybean 🫘', 'Cotton'];
    if (moist > 20) return ['Sorghum', 'Millet', 'Chickpea 🫘', 'Mustard'];
    return ['Drought-tolerant crops', 'Millets', 'Bajra'];
  }

  /// Estimated cultivated area text based on NDVI coverage
  String get cultivatedAreaEst {
    if (ndvi > 0.5) return '~78% of visible area is under active cultivation';
    if (ndvi > 0.3) return '~52% of visible area has active vegetation';
    return '~28% of visible area — low cultivation activity';
  }
}

class SatelliteService {
  static SatelliteService? _instance;
  static SatelliteService get instance => _instance ??= SatelliteService._();
  SatelliteService._();

  /// Fetch soil moisture, precipitation, UV index and temp from Open-Meteo (free, no key)
  Future<SoilWeatherData?> fetchSoilWeather({
    required double lat,
    required double lon,
  }) async {
    try {
      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$lat&longitude=$lon'
        '&current=temperature_2m,windspeed_10m,precipitation,weathercode,uv_index'
        '&hourly=soil_moisture_0_to_1cm,soil_temperature_0cm'
        '&forecast_days=1'
        '&timezone=auto',
      );

      final res = await http.get(url).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final j = jsonDecode(res.body) as Map<String, dynamic>;
        final cur = j['current'] as Map? ?? {};
        final hourly = j['hourly'] as Map? ?? {};

        // Take the first available hourly soil data
        final soilMoistureList = (hourly['soil_moisture_0_to_1cm'] as List?) ?? [];
        final soilTempList = (hourly['soil_temperature_0cm'] as List?) ?? [];
        final soilMoisture = soilMoistureList.isNotEmpty
            ? (soilMoistureList.first as num).toDouble()
            : 0.35;
        final soilTemp = soilTempList.isNotEmpty
            ? (soilTempList.first as num).toDouble()
            : 22.0;

        return SoilWeatherData(
          soilMoisture: soilMoisture,
          soilTemp: soilTemp,
          precipitation: ((cur['precipitation'] ?? 0) as num).toDouble(),
          windspeed: ((cur['windspeed_10m'] ?? 0) as num).toDouble(),
          weatherCode: ((cur['weathercode'] ?? 0) as num).toInt(),
          uvIndex: ((cur['uv_index'] ?? 0) as num).toDouble(),
        );
      }
    } catch (_) {}
    // Fallback demo
    return const SoilWeatherData(
      soilMoisture: 0.38,
      soilTemp: 23.5,
      precipitation: 2.1,
      windspeed: 12.0,
      weatherCode: 1,
      uvIndex: 6.0,
    );
  }

  /// Fetch NASA POWER climate data (daily, free, no key needed)
  Future<NasaPowerData?> fetchNasaData({
    required double lat,
    required double lon,
  }) async {
    try {
      final now = DateTime.now();
      // NASA POWER uses a 2-day lag for data availability
      final yest = now.subtract(const Duration(days: 2));
      final end =
          '${yest.year}${yest.month.toString().padLeft(2, '0')}${yest.day.toString().padLeft(2, '0')}';

      final url = Uri.parse(
        'https://power.larc.nasa.gov/api/temporal/daily/point'
        '?parameters=ALLSKY_SFC_SW_DWN,T2M,RH2M,EVPTRNS'
        '&community=AG'
        '&longitude=$lon&latitude=$lat'
        '&start=$end&end=$end'
        '&format=JSON',
      );

      final res = await http.get(url).timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        final j = jsonDecode(res.body) as Map<String, dynamic>;
        final params =
            j['properties']?['parameter'] as Map<String, dynamic>? ?? {};
        double first(String k) {
          final m = params[k] as Map?;
          if (m == null || m.isEmpty) return 0.0;
          return (m.values.first as num).toDouble();
        }

        return NasaPowerData(
          solarRadiation: first('ALLSKY_SFC_SW_DWN'),
          surfaceTemp: first('T2M'),
          relativeHumidity: first('RH2M'),
          evapotranspiration: first('EVPTRNS'),
        );
      }
    } catch (_) {}
    return const NasaPowerData(
      solarRadiation: 18.4,
      surfaceTemp: 26.0,
      relativeHumidity: 62.0,
      evapotranspiration: 4.2,
    );
  }

  /// Reverse geocode using Nominatim (free, no key)
  Future<String> fetchLocationName({
    required double lat,
    required double lon,
  }) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?lat=$lat&lon=$lon&format=json',
      );
      final res = await http.get(url, headers: {
        'User-Agent': 'CropAI-Flutter/1.0'
      }).timeout(const Duration(seconds: 6));

      if (res.statusCode == 200) {
        final j = jsonDecode(res.body) as Map<String, dynamic>;
        final addr = j['address'] as Map? ?? {};
        final parts = <String>[];
        if (addr['county'] != null) parts.add(addr['county']);
        if (addr['state'] != null) parts.add(addr['state']);
        if (parts.isNotEmpty) return parts.join(', ');
        return j['display_name']?.toString().split(',').take(2).join(', ') ??
            'Unknown Location';
      }
    } catch (_) {}
    return 'Farm Location';
  }

  /// Compute simulated NDVI based on surface temp + solar radiation
  /// In a real app this would come from Sentinel-2 band ratios
  double computeSimulatedNDVI({
    required double solarRadiation,
    required double soilMoisture,
    required int month,
  }) {
    // Growing season bonus (Kharif: Jun-Nov, Rabi: Nov-Apr)
    double seasonFactor = 1.0;
    if (month >= 7 && month <= 10) seasonFactor = 1.25; // Peak Kharif
    if (month >= 12 || month <= 3) seasonFactor = 1.15; // Peak Rabi

    // Base NDVI from solar + soil moisture
    double base = (soilMoisture * 0.6 + (solarRadiation / 30.0) * 0.4);
    double ndvi = (base * seasonFactor).clamp(0.05, 0.95);
    return double.parse(ndvi.toStringAsFixed(3));
  }

  /// Fetch everything and return a combined SatelliteAnalysis
  Future<SatelliteAnalysis> fetchFullAnalysis({
    required double lat,
    required double lon,
  }) async {
    final results = await Future.wait([
      fetchSoilWeather(lat: lat, lon: lon),
      fetchNasaData(lat: lat, lon: lon),
      fetchLocationName(lat: lat, lon: lon),
    ]);

    // ignore: avoid_dynamic_calls
    final soil = results[0] as SoilWeatherData? ??
        const SoilWeatherData(
          soilMoisture: 0.38,
          soilTemp: 23.5,
          precipitation: 2.1,
          windspeed: 12.0,
          weatherCode: 1,
          uvIndex: 5.0,
        );
    // ignore: avoid_dynamic_calls
    final nasa = results[1] as NasaPowerData? ??
        const NasaPowerData(
          solarRadiation: 18.4,
          surfaceTemp: 26.0,
          relativeHumidity: 62.0,
          evapotranspiration: 4.2,
        );
    final locationName = results[2] as String;

    final ndvi = computeSimulatedNDVI(
      solarRadiation: nasa.solarRadiation,
      soilMoisture: soil.soilMoisture,
      month: DateTime.now().month,
    );

    return SatelliteAnalysis(
      ndvi: ndvi,
      soil: soil,
      nasa: nasa,
      locationName: locationName,
    );
  }
}
