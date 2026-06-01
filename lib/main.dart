import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'providers/app_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Enable local caching so writes complete from local cache without waiting for server ACK.
  // Wrapped in try-catch because multi-tab or restricted browsers may reject the setting.
  try {
    FirebaseFirestore.instance.settings =
        const Settings(persistenceEnabled: true);
  } catch (_) {}
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const CoolCareApp(),
    ),
  );
}
