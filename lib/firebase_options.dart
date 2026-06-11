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
        return windows;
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
    apiKey: 'AIzaSyBcGu4bCh8h-gNed1_DPI9xpvM8_Qki1X4',
    appId: '1:589806088386:web:65c004bd9a257b04968b5b',
    messagingSenderId: '589806088386',
    projectId: 'aptcoder-84f9e',
    authDomain: 'aptcoder-84f9e.firebaseapp.com',
    storageBucket: 'aptcoder-84f9e.firebasestorage.app',
    measurementId: 'G-X0C7JPVG05',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDASbc-9Dz2eLPZglbkaYmThGdgoMU9fSQ',
    appId: '1:809871919438:android:ccfba63bfe1f397972761f',
    messagingSenderId: '809871919438',
    projectId: 'chat-89674',
    storageBucket: 'chat-89674.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD7-WpdDrm3nYIYPvJIES7atwpLy6Mm9bw',
    appId: '1:809871919438:ios:24add136b8ec423e72761f',
    messagingSenderId: '809871919438',
    projectId: 'chat-89674',
    storageBucket: 'chat-89674.firebasestorage.app',
    iosBundleId: 'com.chat.app.chatApp',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyA9iPgIbBk3q9n01B5Ci4tbPKRUy4iIGPo',
    appId: '1:589806088386:ios:63ec6211da1d6fba968b5b',
    messagingSenderId: '589806088386',
    projectId: 'aptcoder-84f9e',
    storageBucket: 'aptcoder-84f9e.firebasestorage.app',
    androidClientId: '589806088386-1bm5ev93huvf76p4s0ijrfnn4mn9b2t3.apps.googleusercontent.com',
    iosClientId: '589806088386-qrcp19ckpp735hliesf9bl5ouppgrok8.apps.googleusercontent.com',
    iosBundleId: 'com.chat.app.chatApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBcGu4bCh8h-gNed1_DPI9xpvM8_Qki1X4',
    appId: '1:589806088386:web:8e81e56f67fc07e8968b5b',
    messagingSenderId: '589806088386',
    projectId: 'aptcoder-84f9e',
    authDomain: 'aptcoder-84f9e.firebaseapp.com',
    storageBucket: 'aptcoder-84f9e.firebasestorage.app',
    measurementId: 'G-M298SS6EP6',
  );
}
