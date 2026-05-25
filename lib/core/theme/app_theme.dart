import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0A0A0A), // Negro más profundo
      primaryColor: const Color(0xFF7000FF), // Morado eléctrico
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF7000FF),
        secondary: Color(0xFF00E5FF), // Cian complementario para contrastes
        surface: Color(0xFF141414), // Gris súper oscuro para las tarjetas
        // ignore: deprecated_member_use
        background: Color(0xFF0A0A0A),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent, // AppBar transparente moderno
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
            fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.2),
      ),
      cardTheme: CardThemeData(
        // <-- CORRECCIÓN: Ahora es CardThemeData
        color: const Color(0xFF141414),
        elevation: 8,
        shadowColor:
            const Color(0xFF7000FF).withValues(alpha: 0.2), // <-- CORRECCIÓN
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF7000FF),
          foregroundColor: Colors.white,
          elevation: 5,
          shadowColor:
              const Color(0xFF7000FF).withValues(alpha: 0.5), // <-- CORRECCIÓN
          minimumSize: const Size(double.infinity, 56),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
      ),
    );
  }
}
