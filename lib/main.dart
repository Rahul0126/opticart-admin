import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'views/screens/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const OpticartAdminApp());
}

class OpticartAdminApp extends StatelessWidget {
  const OpticartAdminApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Opticart Admin',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF6F7F4),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF18866B)),
    ),
    home: const AuthGate(),
  );
}
