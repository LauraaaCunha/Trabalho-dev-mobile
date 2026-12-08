import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const AlertaBairroApp());
}

class AlertaBairroApp extends StatelessWidget {
  const AlertaBairroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alerta Bairro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
