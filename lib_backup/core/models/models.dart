
class FarmerModel {
  final String id;
  final String name;
  final String phone;
  final String village;
  final String district;
  final String state;
  final String languageCode;
  final String? profileImageUrl;
  final DateTime createdAt;
  final int totalFarms;
  final bool isAdmin;

  const FarmerModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.village,
    required this.district,
    required this.state,
    this.languageCode = 'en',
    this.profileImageUrl,
    required this.createdAt,
    this.totalFarms = 0,
    this.isAdmin = false,
  });

  factory FarmerModel.fromMap(Map<String, dynamic> map) {
    return FarmerModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      village: map['village'] ?? '',
      district: map['district'] ?? '',
      state: map['state'] ?? '',
      languageCode: map['languageCode'] ?? 'en',
      profileImageUrl: map['profileImageUrl'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      totalFarms: map['totalFarms'] ?? 0,
      isAdmin: map['isAdmin'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'village': village,
      'district': district,
      'state': state,
      'languageCode': languageCode,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'totalFarms': totalFarms,
      'isAdmin': isAdmin,
    };
  }

  FarmerModel copyWith({
    String? name,
    String? phone,
    String? village,
    String? district,
    String? state,
    String? languageCode,
    String? profileImageUrl,
    int? totalFarms,
    bool? isAdmin,
  }) {
    return FarmerModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
      languageCode: languageCode ?? this.languageCode,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt,
      totalFarms: totalFarms ?? this.totalFarms,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }
}

class FarmModel {
  final String id;
  final String farmerId;
  final String name;
  final double latitude;
  final double longitude;
  final double areaAcres;
  final String soilType;
  final double phLevel;
  final double moisturePercent;
  final double nitrogen;
  final double phosphorus;
  final double potassium;
  final DateTime createdAt;
  final String season;

  const FarmModel({
    required this.id,
    required this.farmerId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.areaAcres,
    this.soilType = 'Loamy',
    this.phLevel = 7.0,
    this.moisturePercent = 50.0,
    this.nitrogen = 50.0,
    this.phosphorus = 50.0,
    this.potassium = 50.0,
    required this.createdAt,
    this.season = 'Kharif',
  });

  factory FarmModel.fromMap(Map<String, dynamic> map) {
    return FarmModel(
      id: map['id'] ?? '',
      farmerId: map['farmerId'] ?? '',
      name: map['name'] ?? 'My Farm',
      latitude: (map['latitude'] ?? 20.0).toDouble(),
      longitude: (map['longitude'] ?? 78.0).toDouble(),
      areaAcres: (map['areaAcres'] ?? 1.0).toDouble(),
      soilType: map['soilType'] ?? 'Loamy',
      phLevel: (map['phLevel'] ?? 7.0).toDouble(),
      moisturePercent: (map['moisturePercent'] ?? 50.0).toDouble(),
      nitrogen: (map['nitrogen'] ?? 50.0).toDouble(),
      phosphorus: (map['phosphorus'] ?? 50.0).toDouble(),
      potassium: (map['potassium'] ?? 50.0).toDouble(),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      season: map['season'] ?? 'Kharif',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'farmerId': farmerId,
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'areaAcres': areaAcres,
        'soilType': soilType,
        'phLevel': phLevel,
        'moisturePercent': moisturePercent,
        'nitrogen': nitrogen,
        'phosphorus': phosphorus,
        'potassium': potassium,
        'createdAt': createdAt.toIso8601String(),
        'season': season,
      };

  FarmModel copyWith({
    String? name,
    double? latitude,
    double? longitude,
    double? areaAcres,
    String? soilType,
    double? phLevel,
    double? moisturePercent,
    double? nitrogen,
    double? phosphorus,
    double? potassium,
    String? season,
  }) =>
      FarmModel(
        id: id,
        farmerId: farmerId,
        name: name ?? this.name,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        areaAcres: areaAcres ?? this.areaAcres,
        soilType: soilType ?? this.soilType,
        phLevel: phLevel ?? this.phLevel,
        moisturePercent: moisturePercent ?? this.moisturePercent,
        nitrogen: nitrogen ?? this.nitrogen,
        phosphorus: phosphorus ?? this.phosphorus,
        potassium: potassium ?? this.potassium,
        createdAt: createdAt,
        season: season ?? this.season,
      );
}

class PredictionModel {
  final String id;
  final String farmId;
  final String farmerId;
  final String cropId;
  final String cropName;
  final DateTime predictedAt;
  final double yieldTonsPerAcre;
  final double totalYieldTons;
  final String bestPlantingWindow;
  final Map<String, double> fertilizerRecommendation; // N, P, K in kg/acre
  final String irrigationSchedule;
  final double droughtRisk;
  final double floodRisk;
  final double lowYieldRisk;
  final double diseaseRisk;
  final double pestRisk;
  final List<String> alternativeCrops;
  final double profitEstimateINR;
  final String season;

  const PredictionModel({
    required this.id,
    required this.farmId,
    required this.farmerId,
    required this.cropId,
    required this.cropName,
    required this.predictedAt,
    required this.yieldTonsPerAcre,
    required this.totalYieldTons,
    required this.bestPlantingWindow,
    required this.fertilizerRecommendation,
    required this.irrigationSchedule,
    required this.droughtRisk,
    required this.floodRisk,
    required this.lowYieldRisk,
    required this.diseaseRisk,
    required this.pestRisk,
    required this.alternativeCrops,
    required this.profitEstimateINR,
    this.season = 'Kharif',
  });

  double get overallRisk =>
      (droughtRisk + floodRisk + lowYieldRisk + diseaseRisk + pestRisk) / 5;

  String get riskLevel {
    final r = overallRisk;
    if (r < 30) return 'Low';
    if (r < 60) return 'Moderate';
    return 'High';
  }

  factory PredictionModel.fromMap(Map<String, dynamic> map) {
    return PredictionModel(
      id: map['id'] ?? '',
      farmId: map['farmId'] ?? '',
      farmerId: map['farmerId'] ?? '',
      cropId: map['cropId'] ?? '',
      cropName: map['cropName'] ?? '',
      predictedAt: map['predictedAt'] != null
          ? DateTime.parse(map['predictedAt'])
          : DateTime.now(),
      yieldTonsPerAcre: (map['yieldTonsPerAcre'] ?? 0).toDouble(),
      totalYieldTons: (map['totalYieldTons'] ?? 0).toDouble(),
      bestPlantingWindow: map['bestPlantingWindow'] ?? '',
      fertilizerRecommendation:
          Map<String, double>.from(map['fertilizerRecommendation'] ?? {}),
      irrigationSchedule: map['irrigationSchedule'] ?? '',
      droughtRisk: (map['droughtRisk'] ?? 0).toDouble(),
      floodRisk: (map['floodRisk'] ?? 0).toDouble(),
      lowYieldRisk: (map['lowYieldRisk'] ?? 0).toDouble(),
      diseaseRisk: (map['diseaseRisk'] ?? 0).toDouble(),
      pestRisk: (map['pestRisk'] ?? 0).toDouble(),
      alternativeCrops: List<String>.from(map['alternativeCrops'] ?? []),
      profitEstimateINR: (map['profitEstimateINR'] ?? 0).toDouble(),
      season: map['season'] ?? 'Kharif',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'farmId': farmId,
        'farmerId': farmerId,
        'cropId': cropId,
        'cropName': cropName,
        'predictedAt': predictedAt.toIso8601String(),
        'yieldTonsPerAcre': yieldTonsPerAcre,
        'totalYieldTons': totalYieldTons,
        'bestPlantingWindow': bestPlantingWindow,
        'fertilizerRecommendation': fertilizerRecommendation,
        'irrigationSchedule': irrigationSchedule,
        'droughtRisk': droughtRisk,
        'floodRisk': floodRisk,
        'lowYieldRisk': lowYieldRisk,
        'diseaseRisk': diseaseRisk,
        'pestRisk': pestRisk,
        'alternativeCrops': alternativeCrops,
        'profitEstimateINR': profitEstimateINR,
        'season': season,
      };
}

class WeatherModel {
  final double temperature;
  final double humidity;
  final double rainfall;
  final double windSpeed;
  final String condition;
  final String iconCode;
  final int uvIndex;
  final double feelsLike;
  final List<DayForecast> forecast;
  final DateTime updatedAt;

  const WeatherModel({
    required this.temperature,
    required this.humidity,
    required this.rainfall,
    required this.windSpeed,
    required this.condition,
    required this.iconCode,
    required this.uvIndex,
    required this.feelsLike,
    required this.forecast,
    required this.updatedAt,
  });

  factory WeatherModel.fromOpenWeatherMap(Map<String, dynamic> json) {
    final main = json['main'] ?? {};
    final wind = json['wind'] ?? {};
    final weather = (json['weather'] as List?)?.first ?? {};
    final rain = json['rain'] ?? {};

    return WeatherModel(
      temperature: (main['temp'] ?? 25.0).toDouble() - 273.15,
      humidity: (main['humidity'] ?? 60.0).toDouble(),
      rainfall: (rain['1h'] ?? 0.0).toDouble(),
      windSpeed: (wind['speed'] ?? 0.0).toDouble(),
      condition: weather['description'] ?? 'Clear',
      iconCode: weather['icon'] ?? '01d',
      uvIndex: 0,
      feelsLike: (main['feels_like'] ?? 25.0).toDouble() - 273.15,
      forecast: [],
      updatedAt: DateTime.now(),
    );
  }

  // Mock weather for offline / demo
  factory WeatherModel.demo() {
    return WeatherModel(
      temperature: 28.5,
      humidity: 65,
      rainfall: 2.3,
      windSpeed: 12.0,
      condition: 'Partly Cloudy',
      iconCode: '02d',
      uvIndex: 6,
      feelsLike: 31.0,
      forecast: List.generate(
        7,
        (i) => DayForecast(
          date: DateTime.now().add(Duration(days: i + 1)),
          high: 28 + i.toDouble(),
          low: 18 + i.toDouble(),
          rainfall: i % 3 == 0 ? 12.0 : 0.0,
          condition: i % 3 == 0 ? 'Rainy' : 'Sunny',
          iconCode: i % 3 == 0 ? '10d' : '01d',
        ),
      ),
      updatedAt: DateTime.now(),
    );
  }
}

class DayForecast {
  final DateTime date;
  final double high;
  final double low;
  final double rainfall;
  final String condition;
  final String iconCode;

  const DayForecast({
    required this.date,
    required this.high,
    required this.low,
    required this.rainfall,
    required this.condition,
    required this.iconCode,
  });
}

class AlertModel {
  final String id;
  final String title;
  final String body;
  final String type; // 'weather', 'pest', 'irrigation', 'market'
  final String severity; // 'low', 'medium', 'high'
  final DateTime createdAt;
  final bool isRead;
  final String? farmId;

  const AlertModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.severity,
    required this.createdAt,
    this.isRead = false,
    this.farmId,
  });

  factory AlertModel.fromMap(Map<String, dynamic> map) => AlertModel(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        body: map['body'] ?? '',
        type: map['type'] ?? 'weather',
        severity: map['severity'] ?? 'low',
        createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
        isRead: map['isRead'] ?? false,
        farmId: map['farmId'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type,
        'severity': severity,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
        'farmId': farmId,
      };
}
