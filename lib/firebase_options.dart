import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: "AIzaSyBznDBxzjHipFvyEUqjnAE41AP9IjA6ePI",
      appId: "1:1011078230012:android:f694d25c3406a7dca38c79",
      messagingSenderId: "1011078230012",
      projectId: "worknest-188f1",
      storageBucket: "worknest-188f1.firebasestorage.app",
    );
  }
}
