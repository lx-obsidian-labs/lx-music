import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return _android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions.currentPlatform is not supported yet.',
        );
    }
  }

  static const FirebaseOptions _android = FirebaseOptions(
    apiKey: 'AIzaSyDIVIKsX4_K27lvHzIalwKVoX2NWLh6EjY',
    appId: '1:956472077868:android:85210eaeb4f46a0ee36b89',
    messagingSenderId: '956472077868',
    projectId: 'lx-music-lxo',
    storageBucket: 'lx-music-lxo.firebasestorage.app',
  );
}
