import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Firebase project options from the supplied Android client configuration.
/// Add platform-specific Firebase apps before enabling other targets.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web requires a registered Firebase web app.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Firebase is currently configured for Android only.');
    }
  }

  static const android = FirebaseOptions(
    apiKey: 'AIzaSyDKN1nAbacUzqpZp43KGExo7YKyqLb5rgM',
    appId: '1:138930354333:android:2dabaac023fadcd4e3fc74',
    messagingSenderId: '138930354333',
    projectId: 'opti-cart-e3194',
    storageBucket: 'opti-cart-e3194.firebasestorage.app',
  );
}
