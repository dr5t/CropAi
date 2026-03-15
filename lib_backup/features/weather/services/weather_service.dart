import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cropai/core/models/models.dart';
import 'package:cropai/core/constants/app_constants.dart';
import 'package:cropai/core/storage/database_service.dart';

class WeatherService {
  static WeatherService? _instance;
  static WeatherService get instance => _instance ??= WeatherService._();
  WeatherService._();

  Future<WeatherModel> getCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final url =
          '${AppConstants.weatherBaseUrl}/weather?lat=$latitude&lon=$longitude'
          '&appid=${AppConstants.weatherApiKey}';
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        
        // Cache this successful response
        json['source'] = 'live'; // Add meta flag
        await DatabaseService.saveWeatherData(json);
        
        return WeatherModel.fromOpenWeatherMap(json);
      }
    } catch (e) {
      // Offline or error: Fallback to Cached Data
      final cachedJson = DatabaseService.getCachedWeatherData();
      if (cachedJson != null) {
        cachedJson['source'] = 'cached';
        return WeatherModel.fromOpenWeatherMap(cachedJson);
      }
    }
    
    // Total failure + no cache = demo data
    return WeatherModel.demo();
  }

  Future<List<DayForecast>> getForecast({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final url =
          '${AppConstants.weatherBaseUrl}/forecast?lat=$latitude&lon=$longitude'
          '&appid=${AppConstants.weatherApiKey}&cnt=40';
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final list = json['list'] as List? ?? [];
        final Map<String, DayForecast> dailyMap = {};

        for (final item in list) {
          final dt = DateTime.fromMillisecondsSinceEpoch(
              ((item['dt'] as int) * 1000));
          final dayKey = '${dt.year}-${dt.month}-${dt.day}';
          if (!dailyMap.containsKey(dayKey)) {
            final main = item['main'] ?? {};
            final weather = (item['weather'] as List?)?.first ?? {};
            final rain = item['rain'] ?? {};
            dailyMap[dayKey] = DayForecast(
              date: dt,
              high: ((main['temp_max'] ?? 298.0) as num).toDouble() - 273.15,
              low: ((main['temp_min'] ?? 288.0) as num).toDouble() - 273.15,
              rainfall: ((rain['3h'] ?? 0.0) as num).toDouble(),
              condition: weather['description'] ?? 'Clear',
              iconCode: weather['icon'] ?? '01d',
            );
          }
        }
        return dailyMap.values.toList()
          ..sort((a, b) => a.date.compareTo(b.date));
      }
    } catch (_) {}
    return WeatherModel.demo().forecast;
  }

  /// Historical monthly rainfall from NASA POWER API
  Future<Map<String, double>> getHistoricalRainfall({
    required double latitude,
    required double longitude,
    int years = 1,
  }) async {
    try {
      final end = DateTime.now();
      final start = DateTime(end.year - years, end.month, end.day);
      final url = '${AppConstants.nasaPowerUrl}'
          '?parameters=PRECTOTCORR'
          '&community=AG'
          '&longitude=$longitude'
          '&latitude=$latitude'
          '&start=${_formatDate(start)}'
          '&end=${_formatDate(end)}'
          '&format=JSON';

      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data =
            json['properties']?['parameter']?['PRECTOTCORR'] as Map? ?? {};
        // Aggregate to monthly
        final Map<String, double> monthly = {};
        data.forEach((key, value) {
          final month = key.substring(0, 6); // YYYYMM
          monthly[month] = (monthly[month] ?? 0) +
              (value as num).toDouble().clamp(0, double.infinity);
        });
        return monthly;
      }
    } catch (_) {}
    // Demo historical data
    return {
      for (var i = 1; i <= 12; i++)
        '2024${i.toString().padLeft(2, '0')}':
            [45, 30, 20, 15, 60, 120, 180, 160, 110, 70, 30, 25][i - 1]
                .toDouble()
    };
  }

  String _formatDate(DateTime dt) =>
      '${dt.year}${dt.month.toString().padLeft(2, '0')}${dt.day.toString().padLeft(2, '0')}';
}
