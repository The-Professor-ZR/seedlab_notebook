import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'app/app.dart';
import 'app/app_router.dart';
import 'data/reoistory/species_repo.dart';
import 'data/source/firestore_source.dart';
import 'data/source/prefs_source.dart';
import 'firebase_options.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirestoreSource.configure();
  SpeciesRepo().purgeExpired();

  try {
    onboardingSeenAtStart = await PrefsSource().onboardingSeen();
  } catch (_) {
    onboardingSeenAtStart = true;
  }

  runApp(const SeedLabApp());
  FlutterNativeSplash.remove();
}