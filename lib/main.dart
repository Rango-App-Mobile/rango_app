import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rango_app/app/app.dart';
import 'package:rango_app/app/missing_keys_app.dart';
import 'package:rango_app/data/onboarding_repository.dart';
import 'package:rango_app/data/shared_prefs_onboarding_repository.dart';
import 'package:rango_app/firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseOptions = DefaultFirebaseOptions.currentPlatform;
  // The running app only shows real data: the fakes are for tests.
  if (firebaseOptions == null) {
    runApp(const MissingKeysApp());
    return;
  }
  await Firebase.initializeApp(options: firebaseOptions);
  // Read once here so the router can ask "was the onboarding seen?" without
  // waiting.
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        onboardingRepositoryProvider.overrideWithValue(
          SharedPrefsOnboardingRepository(prefs),
        ),
      ],
      child: const RangoApp(),
    ),
  );
}
