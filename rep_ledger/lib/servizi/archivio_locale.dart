// Salva e legge i dati locali tramite il database NoSQL Hive CE

import 'package:hive_ce/hive_ce.dart';
import 'package:rep_ledger/modelli/esercizio.dart';
import 'package:rep_ledger/modelli/scheda.dart';
import 'package:rep_ledger/modelli/sessione.dart';

/// Servizio dedicato al salvataggio e caricamento locale (offline-first).
/// Usa Hive CE: file binari su Android e IndexedDB su Web senza differenze di codice.
class ArchivioLocale {
  /// Restituisce il Box richiesto se già aperto, altrimenti lo apre in sicurezza.
  Future<Box> _ottieniBox(String nome) async {
    if (Hive.isBoxOpen(nome)) {
      return Hive.box(nome);
    }
    return await Hive.openBox(nome);
  }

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

  Future<List<Esercizio>> caricaEsercizi() async {
    final box = await _ottieniBox('esercizi');
    if (box.isEmpty) {
      return List<Esercizio>.from(Esercizio.catalogoIniziale);
    }

    return box.values
        .map((item) => Esercizio.fromJson(_convertiMappa(item as Map)))
        .toList();
  }

  Future<void> salvaEsercizi(List<Esercizio> esercizi) async {
    final box = await _ottieniBox('esercizi');
    await box.clear();
    await box.putAll({
      for (final e in esercizi) e.id: e.toJson(),
    });
  }

  // --- SCHEDE ---

  Future<List<SchedaAllenamento>> caricaSchede() async {
    final box = await _ottieniBox('schede');
    if (box.isEmpty) return [];

    return box.values
        .map((item) => SchedaAllenamento.fromJson(_convertiMappa(item as Map)))
        .toList();
  }

  Future<void> salvaSchede(List<SchedaAllenamento> schede) async {
    final box = await _ottieniBox('schede');
    await box.clear();
    await box.putAll({
      for (final s in schede) s.id: s.toJson(),
    });
  }

  // --- SESSIONI (STORICO ALLENAMENTI) ---

  Future<List<SessioneAllenamento>> caricaSessioni() async {
    final box = await _ottieniBox('sessioni');
    if (box.isEmpty) return [];

    return box.values
        .map((item) => SessioneAllenamento.fromJson(_convertiMappa(item as Map)))
        .toList();
  }

  Future<void> salvaSessioni(List<SessioneAllenamento> sessioni) async {
    final box = await _ottieniBox('sessioni');
    await box.clear();
    await box.putAll({
      for (final s in sessioni) s.id: s.toJson(),
    });
  }
}