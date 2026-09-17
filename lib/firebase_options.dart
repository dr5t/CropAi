import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macOS.',
        );
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for Linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ── Web ──────────────────────────────────────────────────────────────
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyArhO65ag05xnXWPE3dDnJ5NM8iGkhH_Ec',
    appId: '1:608742992275:web:7f3e3f188840a65ee6e066',
    messagingSenderId: '608742992275',
    projectId: 'farmer-e6981',
    authDomain: 'farmer-e6981.firebaseapp.com',
    storageBucket: 'farmer-e6981.firebasestorage.app',
    measurementId: 'G-EGDD3LXWJV',
  );

  // ── Android ──────────────────────────────────────────────────────────
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD_feggxm2BHLU3zW9yEwilDAdM43I_W8s',
    appId: '1:608742992275:android:9198203bdbc9967ae6e066',
    messagingSenderId: '608742992275',
    projectId: 'farmer-e6981',
    storageBucket: 'farmer-e6981.firebasestorage.app',
  );

  // ── iOS ──────────────────────────────────────────────────────────────
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDP0wdIplaVHhp0c5kfdyYANDQQLz_wXuM',
    appId: '1:608742992275:ios:4464ea339226e43be6e066',
    messagingSenderId: '608742992275',
    projectId: 'farmer-e6981',
    storageBucket: 'farmer-e6981.firebasestorage.app',
    iosBundleId: 'com.cropai.cropai',
  );

  // ── Windows (Web-based) ─────────────────────────────────────────────
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyArhO65ag05xnXWPE3dDnJ5NM8iGkhH_Ec',
    appId: '1:608742992275:web:7f3e3f188840a65ee6e066',
    messagingSenderId: '608742992275',
    projectId: 'farmer-e6981',
    authDomain: 'farmer-e6981.firebaseapp.com',
    storageBucket: 'farmer-e6981.firebasestorage.app',
    measurementId: 'G-EGDD3LXWJV',
  );
}
