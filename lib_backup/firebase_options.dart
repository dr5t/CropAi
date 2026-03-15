import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions are not supported for this platform.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyArhO65ag05xnXWPE3dDnJ5NM8iGkhH_Ec',
    appId: '1:608742992275:web:7f3e3f188840a65ee6e066',
    messagingSenderId: '608742992275',
    projectId: 'farmer-e6981',
    authDomain: 'farmer-e6981.firebaseapp.com',
    storageBucket: 'farmer-e6981.firebasestorage.app',
    measurementId: 'G-EGDD3LXWJV',
  );
}
