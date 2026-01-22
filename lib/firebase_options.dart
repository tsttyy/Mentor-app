// GENERATED FILE - DO NOT MODIFY
// Run "flutterfire configure" to update this file.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for the current platform.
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
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // 👇 Copy values from Firebase Console → Project Settings → SDK setup & config
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyDfbZou0xat1tiPCixVhTOOdtQUHKJU0S4",
    appId: "1:3964468085:web:d8ae26355e7b61d5d7313c",
    messagingSenderId: "3964468085",
    projectId: "mentor-caeff",
    authDomain: "mentor-caeff.firebaseapp.com",
    storageBucket: "mentor-caeff.firebasestorage.app",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "YOUR-ANDROID-API-KEY",
    appId: "1:3964468085:android:10bb9e7ba65aca9cd7313c",
    messagingSenderId: "YOUR-SENDER-ID",
    projectId: "YOUR-PROJECT-ID",
    storageBucket: "YOUR-PROJECT.appspot.com",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "YOUR-IOS-API-KEY",
    appId: "1:3964468085:ios:052d7d7b1456d8f0d7313c",
    messagingSenderId: "YOUR-SENDER-ID",
    projectId: "YOUR-PROJECT-ID",
    iosBundleId: "com.example.mentorApp",
    storageBucket: "YOUR-PROJECT.appspot.com",
  );

  static const FirebaseOptions macos = ios;

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: "AIzaSyDfbZou0xat1tiPCixVhTOOdtQUHKJU0S4",
    appId: "1:3964468085:web:910727f2ae31256cd7313c",
    messagingSenderId: "3964468085",
    projectId: "mentor-caeff",
    storageBucket: "mentor-caeff.firebasestorage.app",
  );
}
