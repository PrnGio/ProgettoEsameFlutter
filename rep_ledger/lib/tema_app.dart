// Definisce palette e temi Material chiaro e scuro dell’app.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Definisce colori, forme e tipografia dell'app per tema scuro e chiaro.
class TemaApp {
  // Colore principale dell'app (Verde Smeraldo)
  static const Color _colorePrimario = Color(0xFF10B981);

  // CAMBIA QUESTA PAROLA PER TESTARE I 4 STILI CON HOT RELOAD ('r'):
  // Opzioni: 'jakarta' | 'space' | 'outfit' | 'barlow'
  static const String _fontScelto = 'jakarta';

  /// Applica il font scelto mantenendo intatti i colori del tema (scuro o chiaro).
  static TextTheme _applicaFont(TextTheme base) {
    switch (_fontScelto) {
      case 'space':
        // Tecnico e geometrico, ottimo per numeri e pesi
        return GoogleFonts.spaceGroteskTextTheme(base);
      case 'outfit':
        // Morbido, moderno e molto leggibile
        return GoogleFonts.outfitTextTheme(base);
      case 'barlow':
        // Sportivo e grintoso, stile cronometro da palestra
        return GoogleFonts.barlowTextTheme(base);
      case 'jakarta':
      default:
        // Pulito e contemporaneo (stile app fitness moderne)
        return GoogleFonts.plusJakartaSansTextTheme(base);
    }
  }

  /// Configurazione completa per il TEMA SCURO.
  static ThemeData get temaScuro {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _colorePrimario,
      brightness: Brightness.dark,
      surface: const Color(0xFF12151A),
    );

    // Creiamo prima il tema base scuro...
    final base = ThemeData(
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

    // ...e poi applichiamo il font scelto sopra la tipografia scura
    return base.copyWith(
      textTheme: _applicaFont(base.textTheme),
    );
  }

  /// Configurazione completa per il TEMA CHIARO.
  static ThemeData get temaChiaro {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _colorePrimario,
      brightness: Brightness.light,
    );

    final base = ThemeData(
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

    return base.copyWith(
      textTheme: _applicaFont(base.textTheme),
    );
  }
}