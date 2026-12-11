// Salva e legge i dati locali tramite il database NoSQL Hive CE

import 'package:hive_ce/hive_ce.dart';
import 'package:rep_ledger/modelli/esercizio.dart';
import 'package:rep_ledger/modelli/scheda.dart';
import 'package:rep_ledger/modelli/sessione.dart';

/// Servizio dedicato al salvataggio e caricamento locale (offline-first).
/// Usa Hive CE: file binari su Android e IndexedDB su Web senza differenze di codice.
class ArchivioLocale {
  // Riferimenti ai tre Box (contenitori) aperti all'avvio in main.dart
  final Box _boxEsercizi = Hive.box('esercizi');
  final Box _boxSchede = Hive.box('schede');
  final Box _boxSessioni = Hive.box('sessioni');

  /// Converte ricorsivamente le mappe restituite da Hive (Map<dynamic, dynamic>)
  /// in Map<String, dynamic> compatibili con i metodi fromJson dei modelli.
  Map<String, dynamic> _convertiMappa(Map<dynamic, dynamic> raw) {
    return raw.map((key, value) {
      if (value is Map) {
        return MapEntry(key.toString(), _convertiMappa(value));
      } else if (value is List) {
        return MapEntry(
          key.toString(),
          value.map((e) => e is Map ? _convertiMappa(e) : e).toList(),
        );
      }
      return MapEntry(key.toString(), value);
    });
  }

  // --- ESERCIZI ---

  /// Legge il catalogo esercizi. Se il Box è vuoto (primo avvio), carica quelli predefiniti.
  Future<List<Esercizio>> caricaEsercizi() async {
    if (_boxEsercizi.isEmpty) {
      return List<Esercizio>.from(Esercizio.catalogoIniziale);
    }

    return _boxEsercizi.values
        .map((item) => Esercizio.fromJson(_convertiMappa(item as Map)))
        .toList();
  }

  /// Salva ogni esercizio nel Box usando il suo id come chiave univoca.
  Future<void> salvaEsercizi(List<Esercizio> esercizi) async {
    await _boxEsercizi.clear();
    await _boxEsercizi.putAll({
      for (final e in esercizi) e.id: e.toJson(),
    });
  }

  // --- SCHEDE ---

  /// Legge le schede create dall'utente. All'inizio restituisce una lista vuota.
  Future<List<SchedaAllenamento>> caricaSchede() async {
    if (_boxSchede.isEmpty) return [];

    return _boxSchede.values
        .map((item) => SchedaAllenamento.fromJson(_convertiMappa(item as Map)))
        .toList();
  }

  /// Salva tutte le schede dell'utente nel Box tramite scrittura batch.
  Future<void> salvaSchede(List<SchedaAllenamento> schede) async {
    await _boxSchede.clear();
    await _boxSchede.putAll({
      for (final s in schede) s.id: s.toJson(),
    });
  }

  // --- SESSIONI (STORICO ALLENAMENTI) ---

  /// Legge lo storico degli allenamenti svolti.
  Future<List<SessioneAllenamento>> caricaSessioni() async {
    if (_boxSessioni.isEmpty) return [];

    return _boxSessioni.values
        .map((item) => SessioneAllenamento.fromJson(_convertiMappa(item as Map)))
        .toList();
  }

  /// Salva lo storico degli allenamenti svolti nel Box.
  Future<void> salvaSessioni(List<SessioneAllenamento> sessioni) async {
    await _boxSessioni.clear();
    await _boxSessioni.putAll({
      for (final s in sessioni) s.id: s.toJson(),
    });
  }
}