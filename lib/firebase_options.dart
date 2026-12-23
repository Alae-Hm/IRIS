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
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDcBNnMtxQYhyYIUlORzwyR7GTK6L8kbIg',
    appId: '1:378722586715:web:4b7af0cae5655c24646f7e',
    messagingSenderId: '378722586715',
    projectId: 'velmora-fb224',
    authDomain: 'velmora-fb224.firebaseapp.com',
    storageBucket: 'velmora-fb224.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAmWuDAUD1yTw7hM-COIQSFV3tL3eEdSQc',
    appId: '1:378722586715:android:1af3eca3762b4a39646f7e',
    messagingSenderId: '378722586715',
    projectId: 'velmora-fb224',
    storageBucket: 'velmora-fb224.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDomyHHIrZH9BFF0QNWmBwOYorii4kuOa4',
    appId: '1:378722586715:ios:974118acebd69b7d646f7e',
    messagingSenderId: '378722586715',
    projectId: 'velmora-fb224',
    storageBucket: 'velmora-fb224.firebasestorage.app',
    iosBundleId: 'com.example.movieMind',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDomyHHIrZH9BFF0QNWmBwOYorii4kuOa4',
    appId: '1:378722586715:ios:974118acebd69b7d646f7e',
    messagingSenderId: '378722586715',
    projectId: 'velmora-fb224',
    storageBucket: 'velmora-fb224.firebasestorage.app',
    iosBundleId: 'com.example.movieMind',
  );
}
