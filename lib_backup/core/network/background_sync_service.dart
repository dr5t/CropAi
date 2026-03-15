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
      
      // Initialize required services in background isolate
      await DatabaseService.init();
      
      if (task == backgroundSyncTask) {
        // Here we could try to fetch new weather for the last known location
        // For demonstration, we simply log the success of the background job
        debugPrint("Background sync running...");
        
        // Wait for recent searches to know where to fetch data for
        final searches = DatabaseService.getRecentSearches();
        if (searches.isNotEmpty) {
          final last = searches.first;
          final lat = last['lat'] as double;
          final lng = last['lng'] as double;
          
          // Fetch and cache secretly
          await WeatherService.instance.getCurrentWeather(
            latitude: lat,
            longitude: lng,
          );
          
          // Sync all local data to Firebase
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
    // Workmanager is not supported on Web
    if (kIsWeb) return;

    try {
      await Workmanager().initialize(
        callbackDispatcher,
        isInDebugMode: false, // Set to true to see logs in console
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
        frequency: const Duration(hours: 1), // Minimum is 15 mins on Android
        constraints: Constraints(
          networkType: NetworkType.connected, // Only run when internet is back
        ),
      );
    } catch (e) {
      debugPrint("Workmanager register error: $e");
    }
  }
}
