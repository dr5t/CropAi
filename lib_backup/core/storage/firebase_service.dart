import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  // Sync a list of weather searches
  static Future<void> syncSearches(List<Map<String, dynamic>> searches) async {
    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      for (final search in searches) {
        // Use timestamp as a simple unique document ID
        final docId = search['timestamp'].toString().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '-');
        final docRef = db.collection('weather_searches').doc(docId);
        batch.set(docRef, search, SetOptions(merge: true));
      }
      await batch.commit();
      debugPrint('Successfully synced ${searches.length} searches to Firebase.');
    } catch (e) {
      debugPrint('Error syncing searches to Firebase: $e');
    }
  }

  // Sync offline alerts
  static Future<void> syncAlerts(List<Map<String, dynamic>> alerts) async {
    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      for (final alert in alerts) {
        // Generate a valid document ID from time
        final timeStr = alert['time']?.toString() ?? DateTime.now().toIso8601String();
        final docId = timeStr.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '-');
        
        final docRef = db.collection('offline_alerts').doc(docId);
        batch.set(docRef, alert, SetOptions(merge: true));
      }
      await batch.commit();
      debugPrint('Successfully synced ${alerts.length} alerts to Firebase.');
    } catch (e) {
      debugPrint('Error syncing alerts to Firebase: $e');
    }
  }
}
