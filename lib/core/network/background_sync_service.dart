import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';
import 'package:cropai/core/storage/database_service.dart';
import 'package:cropai/core/storage/firebase_service.dart';
import 'package:cropai/features/weather/services/weather_service.dart';

const String backgroundSyncTask = "backgroundSyncTask";

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      debugPrint("Native called background task: $task");
      await DatabaseService.init();
      
      if (task == backgroundSyncTask) {
        debugPrint("Background sync running...");
        final searches = DatabaseService.getRecentSearches();
        if (searches.isNotEmpty) {
          final last = searches.first;
          final lat = last['lat'] as double;
          final lng = last['lng'] as double;
          await WeatherService.instance.getCurrentWeather(
            latitude: lat,
            longitude: lng,
          );
          await FirebaseService.syncSearches(DatabaseService.getRecentSearches());
          await FirebaseService.syncAlerts(DatabaseService.getOfflineAlerts());
          
          debugPrint("Background weather sync & Firebase upload complete");
        }
      }
      return Future.value(true);
    } catch (e) {
      debugPrint("Background task failed: $e");
      return Future.value(false);
    }
  });
}

class BackgroundSyncService {
  static Future<void> init() async {
    if (kIsWeb) return;

    try {
      await Workmanager().initialize(
        callbackDispatcher,
        isInDebugMode: false,
      );
    } catch (e) {
      debugPrint("Workmanager init error: $e");
    }
  }

  static void registerPeriodicSync() {
    if (kIsWeb) return;
    
    try {
      Workmanager().registerPeriodicTask(
        "1",
        backgroundSyncTask,
        frequency: const Duration(hours: 1), 
        constraints: Constraints(
          networkType: NetworkType.connected, 
        ),
      );
    } catch (e) {
      debugPrint("Workmanager register error: $e");
    }
  }
}
