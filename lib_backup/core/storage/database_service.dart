import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DatabaseService {
  static const String weatherBoxName = 'weatherBox';
  static const String appsDataBoxName = 'appDataBox';

  static Future<void> init() async {
    try {
      await Hive.initFlutter();
      await Hive.openBox(weatherBoxName);
      await Hive.openBox(appsDataBoxName);
    } catch (e) {
      // Ignore if already open or if there was an error
      debugPrint('Hive init error: $e');
    }
  }

  // --- Weather Methods ---
  
  static Future<void> saveWeatherData(Map<String, dynamic> data) async {
    final box = Hive.box(weatherBoxName);
    await box.put('currentWeather', data);
    await box.put('weatherLastUpdated', DateTime.now().toIso8601String());
  }

  static Map<String, dynamic>? getCachedWeatherData() {
    final box = Hive.box(weatherBoxName);
    final data = box.get('currentWeather');
    if (data != null) {
      return Map<String, dynamic>.from(data as Map);
    }
    return null;
  }

  static DateTime? getWeatherLastUpdated() {
    final box = Hive.box(weatherBoxName);
    final dateString = box.get('weatherLastUpdated');
    if (dateString != null) {
      return DateTime.tryParse(dateString.toString());
    }
    return null;
  }

  // --- Search History Methods ---

  static Future<void> saveSearchLocation(String locationName, double lat, double lng) async {
    final box = Hive.box(appsDataBoxName);
    List<dynamic> searches = box.get('recentSearches', defaultValue: []);
    
    // Create new search entry
    final newSearch = {
      'name': locationName,
      'lat': lat,
      'lng': lng,
      'timestamp': DateTime.now().toIso8601String(),
    };

    // Remove duplicates (by name) and add to top
    searches.removeWhere((item) => (item as Map)['name'] == locationName);
    searches.insert(0, newSearch);

    // Keep only last 10
    if (searches.length > 10) {
      searches = searches.sublist(0, 10);
    }

    await box.put('recentSearches', searches);
  }

  static List<Map<String, dynamic>> getRecentSearches() {
    final box = Hive.box(appsDataBoxName);
    List<dynamic> searches = box.get('recentSearches', defaultValue: []);
    return searches.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  // --- Offline Alerts & AI Config ---
  
  static Future<void> saveOfflineAlerts(List<Map<String, dynamic>> alerts) async {
    final box = Hive.box(appsDataBoxName);
    await box.put('offlineAlerts', alerts);
  }
  
  static List<Map<String, dynamic>> getOfflineAlerts() {
    final box = Hive.box(appsDataBoxName);
    List<dynamic> alerts = box.get('offlineAlerts', defaultValue: []);
    return alerts.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
}
