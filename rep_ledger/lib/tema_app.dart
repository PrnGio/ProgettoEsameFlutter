// Definisce palette e temi Material chiaro e scuro dell’app.

import 'package:flutter/material.dart';

/// Definisce colori e stili dell'app per la modalità scura (default) e chiara.
class TemaApp {
  // Colore principale dell'app (Verde Smeraldo)
  static const Color _colorePrimario = Color(0xFF10B981);

  /// Configurazione completa per il TEMA SCURO.
  static ThemeData get temaScuro {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _colorePrimario,
      brightness: Brightness.dark,
      surface: const Color(0xFF12151A),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0D1015),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0D1015),
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF181C23),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF181C23),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _colorePrimario, width: 1.5),
        ),
      ),
    );
  }

  /// Configurazione completa per il TEMA CHIARO.
  static ThemeData get temaChiaro {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _colorePrimario,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF5F7FA),
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _colorePrimario, width: 1.5),
        ),
      ),
    );
  }
}