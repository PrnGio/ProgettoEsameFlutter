// Definisce palette e temi Material chiaro e scuro dell’app.

import 'package:flutter/material.dart';

/// Classe contenitore che definisce l'identità visiva dell'app (colori, forme, stili)
/// sia per la modalità scura (default) sia per quella chiara.
class TemaApp {
  // Colore principale dell'app (Verde Smeraldo) da cui Material 3 genera tutte le sfumature
  static const Color _colorePrimario = Color(0xFF10B981);

  /// Restituisce la configurazione completa per il TEMA SCURO.
  static ThemeData get temaScuro {
    // Genera automaticamente una palette coerente ottimizzata per sfondi scuri
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _colorePrimario,
      brightness: Brightness.dark,
      surface: const Color(0xFF12151A),
    );

    return ThemeData(
      useMaterial3: true, // Attiva i componenti moderni Material Design 3
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0D1015), // Sfondo principale delle schermate
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0D1015), // Barra superiore dello stesso colore dello sfondo
        elevation: 0, // Rimuove l'ombra sotto la barra superiore per un look piatto e moderno
        centerTitle: false, // Allinea il titolo a sinistra
      ),
      // Stile uniforme per tutte le schede/riquadri (Card) dell'applicazione
      cardTheme: CardThemeData(
        color: const Color(0xFF181C23),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)), // Bordo sottile
        ),
      ),
      // Stile uniforme per tutti i campi di testo (TextField)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF181C23),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        // Bordo verde quando l'utente clicca dentro un campo per scrivere
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _colorePrimario, width: 1.5),
        ),
      ),
    );
  }

  /// Restituisce la configurazione completa per il TEMA CHIARO.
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