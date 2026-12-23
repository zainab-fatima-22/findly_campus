import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'config.dart';
import 'data.dart';
import 'theme.dart';
import 'screens/home.dart';
import 'screens/auth.dart';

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

class FindlyApp extends StatelessWidget {
  const FindlyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(title: 'Findly Campus', debugShowCheckedModeBanner: false, theme: appTheme(), home: store.email.isEmpty ? const WelcomeScreen() : const Shell());
}
