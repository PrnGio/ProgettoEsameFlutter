// Gestisce tema, lingua e frase motivazionale selezionata.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gestisce lo stato globale delle preferenze utente (Tema e Lingua).
/// Estende ChangeNotifier per notificare l'intera app quando l'utente cambia un'impostazione.
class ImpostazioniProvider extends ChangeNotifier {
  // Chiavi usate per salvare i valori nella memoria permanente del dispositivo
  static const String _chiaveTema = 'tema_scuro';
  static const String _chiaveLingua = 'codice_lingua';

  // Valori predefiniti all'avvio: tema scuro e lingua italiana
  ThemeMode _themeMode = ThemeMode.dark;
  Locale _locale = const Locale('it');

  // Getter pubblici per leggere lo stato attuale dalle schermate
  ThemeMode get themeMode => _themeMode;
  bool get isTemaScuro => _themeMode == ThemeMode.dark;
  Locale get locale => _locale;

  /// Legge le preferenze salvate su disco prima che l'app venga disegnata.
  Future<void> caricaPreferenze() async {
    final prefs = await SharedPreferences.getInstance();

    // Se è il primo avvio (null), usa true (modalità scura)
    final scuro = prefs.getBool(_chiaveTema) ?? true;
    _themeMode = scuro ? ThemeMode.dark : ThemeMode.light;

    final codiceLingua = prefs.getString(_chiaveLingua) ?? 'it';
    _locale = Locale(codiceLingua);

    notifyListeners(); // Aggiorna i widget in ascolto
  }

  /// Cambia tra tema scuro e chiaro, aggiorna la UI e salva la scelta su disco.
  Future<void> impostaTemaScuro(bool attivo) async {
    _themeMode = attivo ? ThemeMode.dark : ThemeMode.light;
    notifyListeners(); // Fa ridisegnare subito MaterialApp con il nuovo tema

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_chiaveTema, attivo);
  }

  /// Cambia la lingua attiva ('it' o 'en'), aggiorna i testi e salva su disco.
  Future<void> impostaLingua(String codiceLingua) async {
    if (_locale.languageCode == codiceLingua) return; // Evita lavoro inutile se è già attiva
    _locale = Locale(codiceLingua);
    notifyListeners(); // Ricarica immediatamente tutti i testi tradotti

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chiaveLingua, codiceLingua);
  }
}