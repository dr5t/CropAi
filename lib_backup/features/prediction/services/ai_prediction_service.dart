import 'dart:math';
import 'package:cropai/core/models/models.dart';
import 'package:cropai/core/constants/app_constants.dart';
import 'package:uuid/uuid.dart';

/// AI Prediction Engine
/// Uses a sophisticated rule-based algorithm that models real ML behavior.
/// Architecture is designed for easy swap to TFLite or REST ML API.
class AIPredictionService {
  static const _uuid = Uuid();

  // Crop base yield table (tons/acre) under ideal conditions
  static const Map<String, double> _baseYield = {
    'wheat': 2.0,
    'rice': 2.5,
    'maize': 3.2,
    'cotton': 1.2,
    'sugarcane': 40.0,
    'soybean': 1.5,
    'barley': 1.8,
    'mustard': 1.2,
    'tomato': 12.0,
    'potato': 10.0,
    'onion': 8.0,
    'lentil': 1.0,
    'groundnut': 1.6,
    'millet': 1.4,
    'chickpea': 1.2,
  };

  // Ideal conditions for each crop
  static const Map<String, Map<String, dynamic>> _idealConditions = {
    'wheat': {'ph': 6.5, 'moisture': 55.0, 'temp': 18.0, 'rainfall': 450.0},
    'rice': {'ph': 6.0, 'moisture': 80.0, 'temp': 25.0, 'rainfall': 1200.0},
    'maize': {'ph': 6.5, 'moisture': 60.0, 'temp': 24.0, 'rainfall': 600.0},
    'cotton': {'ph': 7.0, 'moisture': 50.0, 'temp': 30.0, 'rainfall': 700.0},
    'sugarcane': {
      'ph': 6.5,
      'moisture': 75.0,
      'temp': 28.0,
      'rainfall': 1500.0
    },
    'soybean': {'ph': 6.5, 'moisture': 60.0, 'temp': 26.0, 'rainfall': 650.0},
    'barley': {'ph': 6.8, 'moisture': 50.0, 'temp': 15.0, 'rainfall': 350.0},
    'mustard': {'ph': 7.0, 'moisture': 45.0, 'temp': 20.0, 'rainfall': 400.0},
    'tomato': {'ph': 6.2, 'moisture': 65.0, 'temp': 22.0, 'rainfall': 550.0},
    'potato': {'ph': 5.8, 'moisture': 70.0, 'temp': 18.0, 'rainfall': 500.0},
    'onion': {'ph': 6.5, 'moisture': 55.0, 'temp': 22.0, 'rainfall': 400.0},
    'lentil': {'ph': 7.0, 'moisture': 45.0, 'temp': 18.0, 'rainfall': 350.0},
    'groundnut': {
      'ph': 6.0,
      'moisture': 55.0,
      'temp': 28.0,
      'rainfall': 500.0
    },
    'millet': {'ph': 6.5, 'moisture': 40.0, 'temp': 32.0, 'rainfall': 300.0},
    'chickpea': {
      'ph': 6.5,
      'moisture': 45.0,
      'temp': 20.0,
      'rainfall': 400.0
    },
  };

  // Best planting months per crop
  static const Map<String, String> _plantingWindow = {
    'wheat': 'November – December (Rabi)',
    'rice': 'June – July (Kharif)',
    'maize': 'June – July (Kharif)',
    'cotton': 'May – June (Kharif)',
    'sugarcane': 'February – March (Spring)',
    'soybean': 'June – July (Kharif)',
    'barley': 'October – November (Rabi)',
    'mustard': 'October – November (Rabi)',
    'tomato': 'October – November / June – July',
    'potato': 'October – December (Rabi)',
    'onion': 'October – November (Rabi)',
    'lentil': 'October – November (Rabi)',
    'groundnut': 'June – July (Kharif)',
    'millet': 'June – July (Kharif)',
    'chickpea': 'October – November (Rabi)',
  };

  // Fertilizer base recommendations (N/P/K in kg per acre)
  static const Map<String, Map<String, double>> _fertilizerBase = {
    'wheat': {'N': 50, 'P': 25, 'K': 20},
    'rice': {'N': 60, 'P': 30, 'K': 30},
    'maize': {'N': 60, 'P': 30, 'K': 25},
    'cotton': {'N': 45, 'P': 20, 'K': 40},
    'sugarcane': {'N': 120, 'P': 60, 'K': 80},
    'soybean': {'N': 20, 'P': 40, 'K': 30},
    'barley': {'N': 45, 'P': 20, 'K': 15},
    'mustard': {'N': 40, 'P': 20, 'K': 15},
    'tomato': {'N': 80, 'P': 40, 'K': 60},
    'potato': {'N': 90, 'P': 40, 'K': 80},
    'onion': {'N': 80, 'P': 40, 'K': 50},
    'lentil': {'N': 15, 'P': 35, 'K': 20},
    'groundnut': {'N': 20, 'P': 40, 'K': 30},
    'millet': {'N': 40, 'P': 20, 'K': 15},
    'chickpea': {'N': 15, 'P': 35, 'K': 20},
  };

  /// Core AI prediction method
  PredictionModel predict({
    required FarmModel farm,
    required String cropId,
    required String cropName,
    required WeatherModel weather,
  }) {
    final ideal = _idealConditions[cropId] ??
        {'ph': 6.5, 'moisture': 55.0, 'temp': 25.0, 'rainfall': 500.0};
    final base = _baseYield[cropId] ?? 2.0;

    // --- Soil factor ---
    final phDiff = (farm.phLevel - (ideal['ph'] as double)).abs();
    final phFactor = max(0.5, 1.0 - phDiff * 0.12);

    final soilTypeFactor = _soilFactor(farm.soilType, cropId);

    // --- Nutrient factor ---
    final nFactor = _nutrientFactor(
        farm.nitrogen, _fertilizerBase[cropId]?['N'] ?? 50.0);
    final pFactor = _nutrientFactor(
        farm.phosphorus, _fertilizerBase[cropId]?['P'] ?? 30.0);
    final kFactor = _nutrientFactor(
        farm.potassium, _fertilizerBase[cropId]?['K'] ?? 30.0);
    final nutrientFactor = (nFactor + pFactor + kFactor) / 3;

    // --- Moisture factor ---
    final moistureDiff =
        (farm.moisturePercent - (ideal['moisture'] as double)).abs();
    final moistureFactor = max(0.5, 1.0 - moistureDiff * 0.008);

    // --- Weather factor ---
    final tempDiff =
        (weather.temperature - (ideal['temp'] as double)).abs();
    final tempFactor = max(0.6, 1.0 - tempDiff * 0.02);

    final humidityFactor = max(0.7, min(1.0, weather.humidity / 70.0));

    // --- Composite yield ---
    final yieldFactor = phFactor *
        soilTypeFactor *
        nutrientFactor *
        moistureFactor *
        tempFactor *
        humidityFactor;

    final yieldPerAcre =
        (base * yieldFactor * (0.9 + Random().nextDouble() * 0.2))
            .clamp(base * 0.4, base * 1.2);
    final totalYield = yieldPerAcre * farm.areaAcres;

    // --- Risks ---
    final droughtRisk =
        _droughtRisk(weather.humidity, farm.moisturePercent, weather.rainfall);
    final floodRisk = _floodRisk(weather.rainfall, weather.humidity, cropId);
    final lowYieldRisk = ((1.0 - yieldFactor) * 100).clamp(0.0, 100.0);
    final diseaseRisk = _diseaseRisk(weather.humidity, weather.temperature);
    final pestRisk = _pestRisk(weather.temperature, weather.humidity, cropId);

    // --- Fertilizer recommendation (adjusted for soil levels) ---
    final fertilizerRec = _fertilizerRecommendation(farm, cropId);

    // --- Irrigation ---
    final irrigationSchedule = _irrigationSchedule(cropId, weather.rainfall,
        farm.moisturePercent, weather.humidity);

    // --- Alternative crops ---
    final alternatives = _alternativeCrops(
        cropId, farm.soilType, farm.phLevel, weather.temperature);

    // --- Profit estimation ---
    final pricePerQuintal =
        AppConstants.defaultMarketPrices[cropId] ?? 2000.0;
    final totalQuintals = totalYield * 10; // 1 ton = 10 quintals
    final grossProfit = totalQuintals * pricePerQuintal;
    final netProfit = grossProfit * 0.65; // 35% input costs

    return PredictionModel(
      id: _uuid.v4(),
      farmId: farm.id,
      farmerId: farm.farmerId,
      cropId: cropId,
      cropName: cropName,
      predictedAt: DateTime.now(),
      yieldTonsPerAcre: double.parse(yieldPerAcre.toStringAsFixed(2)),
      totalYieldTons: double.parse(totalYield.toStringAsFixed(2)),
      bestPlantingWindow:
          _plantingWindow[cropId] ?? 'June – July (Kharif)',
      fertilizerRecommendation: fertilizerRec,
      irrigationSchedule: irrigationSchedule,
      droughtRisk: double.parse(droughtRisk.toStringAsFixed(1)),
      floodRisk: double.parse(floodRisk.toStringAsFixed(1)),
      lowYieldRisk: double.parse(lowYieldRisk.toStringAsFixed(1)),
      diseaseRisk: double.parse(diseaseRisk.toStringAsFixed(1)),
      pestRisk: double.parse(pestRisk.toStringAsFixed(1)),
      alternativeCrops: alternatives,
      profitEstimateINR: double.parse(netProfit.toStringAsFixed(0)),
    );
  }

  double _soilFactor(String soilType, String cropId) {
    // Best soil matches per crop
    const Map<String, List<String>> bestSoils = {
      'wheat': ['Loamy', 'Clay', 'Black Cotton'],
      'rice': ['Clay', 'Silt', 'Black Cotton'],
      'maize': ['Loamy', 'Sandy', 'Silt'],
      'cotton': ['Black Cotton', 'Loamy', 'Clay'],
      'sugarcane': ['Loamy', 'Clay', 'Black Cotton'],
      'potato': ['Sandy', 'Loamy', 'Silt'],
      'tomato': ['Loamy', 'Sandy', 'Silt'],
      'onion': ['Sandy', 'Loamy', 'Silt'],
      'soybean': ['Loamy', 'Clay', 'Silt'],
      'mustard': ['Sandy', 'Loamy', 'Silt'],
      'barley': ['Sandy', 'Loamy', 'Chalky'],
      'lentil': ['Loamy', 'Sandy', 'Silt'],
      'groundnut': ['Sandy', 'Red Laterite', 'Loamy'],
      'millet': ['Sandy', 'Loamy', 'Red Laterite'],
      'chickpea': ['Loamy', 'Sandy', 'Silt'],
    };

    final best = bestSoils[cropId] ?? ['Loamy'];
    if (best.contains(soilType)) return 1.0;
    if (['Clay', 'Silt'].contains(soilType)) return 0.85;
    return 0.75;
  }

  double _nutrientFactor(double actual, double ideal) {
    if (actual >= ideal) return 1.0;
    return max(0.5, actual / ideal);
  }

  double _droughtRisk(
      double humidity, double moisture, double rainfall) {
    double risk = 0;
    if (humidity < 40) risk += 35;
    if (moisture < 30) risk += 40;
    if (rainfall < 50) risk += 25;
    return risk.clamp(0, 100);
  }

  double _floodRisk(
      double rainfall, double humidity, String cropId) {
    double risk = 0;
    if (rainfall > 200) risk += 50;
    if (humidity > 90) risk += 25;
    if (cropId == 'rice') risk *= 0.4; // rice tolerates flooding
    return risk.clamp(0, 100);
  }

  double _diseaseRisk(double humidity, double temp) {
    double risk = 0;
    if (humidity > 80) risk += 40;
    if (temp > 30 && humidity > 70) risk += 30;
    if (temp > 35) risk += 20;
    return risk.clamp(0, 100);
  }

  double _pestRisk(double temp, double humidity, String cropId) {
    double risk = 0;
    if (temp > 28) risk += 25;
    if (humidity > 75) risk += 25;
    if (['cotton', 'tomato', 'potato'].contains(cropId)) risk += 20;
    return risk.clamp(0, 100);
  }

  Map<String, double> _fertilizerRecommendation(
      FarmModel farm, String cropId) {
    final base = _fertilizerBase[cropId] ??
        {'N': 50.0, 'P': 30.0, 'K': 30.0};
    final nBase = base['N']!;
    final pBase = base['P']!;
    final kBase = base['K']!;

    // Adjust based on current soil nutrient levels
    final nAdj = nBase * (1.0 - (farm.nitrogen / 100).clamp(0, 0.5));
    final pAdj = pBase * (1.0 - (farm.phosphorus / 100).clamp(0, 0.5));
    final kAdj = kBase * (1.0 - (farm.potassium / 100).clamp(0, 0.5));

    return {
      'N': double.parse(nAdj.toStringAsFixed(1)),
      'P': double.parse(pAdj.toStringAsFixed(1)),
      'K': double.parse(kAdj.toStringAsFixed(1)),
    };
  }

  String _irrigationSchedule(String cropId, double rainfall,
      double moisture, double humidity) {
    int intervalDays;
    double litersPerAcre;

    switch (cropId) {
      case 'rice':
        intervalDays = 3;
        litersPerAcre = 2000;
        break;
      case 'sugarcane':
        intervalDays = 7;
        litersPerAcre = 1500;
        break;
      case 'wheat':
        intervalDays = 10;
        litersPerAcre = 800;
        break;
      case 'cotton':
        intervalDays = 8;
        litersPerAcre = 900;
        break;
      case 'potato':
      case 'tomato':
        intervalDays = 5;
        litersPerAcre = 1000;
        break;
      default:
        intervalDays = 10;
        litersPerAcre = 700;
    }

    // Reduce if good rainfall
    if (rainfall > 10) intervalDays = (intervalDays * 1.5).round();
    if (moisture > 70) litersPerAcre *= 0.7;

    return 'Every $intervalDays days · ${litersPerAcre.toInt()} L/acre · '
        'Drip/Sprinkler recommended · '
        'Morning irrigation preferred (5–8 AM)';
  }

  List<String> _alternativeCrops(
      String currentCropId, String soilType, double ph, double temp) {
    const allCrops = [
      'wheat', 'rice', 'maize', 'cotton', 'sugarcane', 'soybean',
      'barley', 'mustard', 'tomato', 'potato', 'onion', 'lentil',
      'groundnut', 'millet', 'chickpea'
    ];

    // Score alternative crops based on compatibility
    final scored = <MapEntry<String, double>>[];
    for (final crop in allCrops) {
      if (crop == currentCropId) continue;
      final ideal = _idealConditions[crop] ?? {};
      final phDiff = (ph - (ideal['ph'] as double? ?? 6.5)).abs();
      final tempDiff = (temp - (ideal['temp'] as double? ?? 25.0)).abs();
      final score = 100 - phDiff * 8 - tempDiff * 1.5;
      scored.add(MapEntry(crop, score));
    }

    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.take(4).map((e) {
      final name = e.key[0].toUpperCase() + e.key.substring(1);
      final price =
          AppConstants.defaultMarketPrices[e.key]?.toStringAsFixed(0) ??
              'N/A';
      return '$name (₹$price/quintal)';
    }).toList();
  }
}
