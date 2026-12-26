import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'config.dart';
import 'data.dart';
import 'theme.dart';
import 'screens/home.dart';
import 'screens/onboarding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (apiKey.isNotEmpty) {
    try {
      await Firebase.initializeApp(options: options);
      store.cloud = true;
      if (await FirebaseAuth.instance.authStateChanges().first != null) store.resume();
    } catch (e) {
      debugPrint('Firebase setup failed, running offline: $e');
    }
  }
  runApp(const FindlyApp());
}

class FindlyApp extends StatefulWidget {
  const FindlyApp({super.key});
  @override
  State<FindlyApp> createState() => _FindlyAppState();
}

class _FindlyAppState extends State<FindlyApp> {
  bool dark = store.dark;

  @override
  void initState() {
    super.initState();
    store.addListener(_onStore);
  }

  void _onStore() {
    if (store.dark == dark) return;
    dark = store.dark;
    setState(() {});
    // Colours are read from global getters, so force every element to rebuild.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      void rebuild(Element e) {
        e.markNeedsBuild();
        e.visitChildren(rebuild);
      }

      (context as Element).visitChildren(rebuild);
    });
  }

  @override
  void dispose() {
    store.removeListener(_onStore);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Findly Campus',
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        themeAnimationDuration: const Duration(milliseconds: 350),
        home: store.email.isEmpty ? const OnboardingScreen() : const Shell(),
      );
}
