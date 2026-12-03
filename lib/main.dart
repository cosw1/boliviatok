import 'package:flutter/material.dart';

import 'auth_page.dart';

// auth_page.dart busca FeedPage aquí; la pantalla principal vive en home_shell.dart
export 'home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BoliviaTokApp());
}

class BoliviaTokApp extends StatelessWidget {
  const BoliviaTokApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BoliviaTok',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const AuthGate(),
    );
  }
}
