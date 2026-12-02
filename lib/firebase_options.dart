// Generated for Firebase project "superwave-delve".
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
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBN6V-g79C07Twv32Iw2IyrWA5LtgyoZYI',
    appId: '1:638032212214:web:f33ec67b549715d32f3cd7',
    messagingSenderId: '638032212214',
    projectId: 'superwave-delve',
    authDomain: 'superwave-delve.firebaseapp.com',
    storageBucket: 'superwave-delve.firebasestorage.app',
    measurementId: 'G-X5PQRMEXHQ',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDc0Mw-vlt9Zjb2OzCK6ZXpNq4pFWoWXRk',
    appId: '1:638032212214:android:b476d6f4fa18010c2f3cd7',
    messagingSenderId: '638032212214',
    projectId: 'superwave-delve',
    storageBucket: 'superwave-delve.firebasestorage.app',
  );
}
