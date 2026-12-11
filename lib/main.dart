import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

const Color corMarca = Color(0xFF176B65);
const Color corFundo = Color(0xFFF4F7F6);
const Color corTexto = Color(0xFF18312F);

void main() {
  runApp(const AlertaBairroApp());
}

class AlertaBairroApp extends StatelessWidget {
  const AlertaBairroApp({super.key});

  @override
  Widget build(BuildContext context) {
    final esquema =
        ColorScheme.fromSeed(
          seedColor: corMarca,
          brightness: Brightness.light,
        ).copyWith(
          primary: corMarca,
          onPrimary: Colors.white,
          secondary: const Color(0xFF477D76),
          tertiary: const Color(0xFFD58A3A),
          surface: Colors.white,
          error: const Color(0xFFB5473C),
        );

    return MaterialApp(
      title: 'Alerta Bairro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: esquema,
        scaffoldBackgroundColor: corFundo,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: corFundo,
          foregroundColor: corTexto,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
        ),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: corTexto,
          displayColor: corTexto,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDCE6E3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDCE6E3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: corMarca, width: 1.6),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFB5473C)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFB5473C), width: 1.6),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 46),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: corMarca,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
