/// Salva e legge i dati locali in formato JSON tramite SharedPreferences


import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rep_ledger/modelli/esercizio.dart';
import 'package:rep_ledger/modelli/scheda.dart';
import 'package:rep_ledger/modelli/sessione.dart';

/// Servizio dedicato al salvataggio e caricamento locale (offline-first).
/// Usa SharedPreferences per garantire compatibilità identica su Android e Web.
class ArchivioLocale {
  // Chiavi univoche con cui i dati vengono salvati nella memoria del dispositivo
  static const String _chiaveEsercizi = 'catalogo_esercizi';
  static const String _chiaveSchede = 'schede_utente';
  static const String _chiaveSessioni = 'storico_sessioni';

  // --- ESERCIZI ---

  /// Legge il catalogo esercizi. Se è il primo avvio (null), carica quelli predefiniti.
  Future<List<Esercizio>> caricaEsercizi() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_chiaveEsercizi);

    if (jsonString == null) {
      // Primo avvio dell'app: restituiamo una copia modificabile del catalogo iniziale
      return List<Esercizio>.from(Esercizio.catalogoIniziale);
    }

    // Decodifica la stringa JSON in una lista dinamica e ricostruisce ogni Esercizio
    final List<dynamic> listaDecodificata = jsonDecode(jsonString) as List<dynamic>;
    return listaDecodificata
        .map((item) => Esercizio.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Salva l'intera lista degli esercizi convertendola in testo JSON.
  Future<void> salvaEsercizi(List<Esercizio> esercizi) async {
    final prefs = await SharedPreferences.getInstance();
    final listaMappe = esercizi.map((e) => e.toJson()).toList();
    await prefs.setString(_chiaveEsercizi, jsonEncode(listaMappe));
  }

  // --- SCHEDE ---

  /// Legge le schede create dall'utente. All'inizio restituisce una lista vuota.
  Future<List<SchedaAllenamento>> caricaSchede() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_chiaveSchede);

    if (jsonString == null) return [];

    final List<dynamic> listaDecodificata = jsonDecode(jsonString) as List<dynamic>;
    return listaDecodificata
        .map((item) => SchedaAllenamento.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Salva tutte le schede dell'utente su disco.
  Future<void> salvaSchede(List<SchedaAllenamento> schede) async {
    final prefs = await SharedPreferences.getInstance();
    final listaMappe = schede.map((s) => s.toJson()).toList();
    await prefs.setString(_chiaveSchede, jsonEncode(listaMappe));
  }

  // --- SESSIONI (STORICO ALLENAMENTI) ---

  /// Legge lo storico degli allenamenti svolti.
  Future<List<SessioneAllenamento>> caricaSessioni() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_chiaveSessioni);

    if (jsonString == null) return [];

    final List<dynamic> listaDecodificata = jsonDecode(jsonString) as List<dynamic>;
    return listaDecodificata
        .map((item) => SessioneAllenamento.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Salva lo storico degli allenamenti svolti su disco.
  Future<void> salvaSessioni(List<SessioneAllenamento> sessioni) async {
    final prefs = await SharedPreferences.getInstance();
    final listaMappe = sessioni.map((s) => s.toJson()).toList();
    await prefs.setString(_chiaveSessioni, jsonEncode(listaMappe));
  }
}