// Importiamo Hive (il database) e i tre "stampini" dei nostri dati
import 'package:hive_ce/hive_ce.dart';
import 'package:rep_ledger/modelli/esercizio.dart';
import 'package:rep_ledger/modelli/scheda.dart';
import 'package:rep_ledger/modelli/sessione.dart';

/// Questa classe è il "magazziniere" dell'app.
/// Tutte le altre schermate non sanno nemmeno che esiste Hive:
/// chiedono solo a lei "dammi le schede" o "salva questo allenamento".
class ArchivioLocale {
  
  /// 1. L'APRI-SCATOLE DI SICUREZZA
  /// Hive ragiona a "scatole" (Box): una per gli esercizi, una per le schede, una per lo storico.
  /// Qui dico: se la scatola è già aperta, passamela; se per qualche motivo è ancora chiusa,
  /// aprila al volo così l'app non va in crash con schermata rossa.
  Future<Box> _ottieniBox(String nome) async {
    if (Hive.isBoxOpen(nome)) {
      return Hive.box(nome);
    }
    return await Hive.openBox(nome);
  }

  /// 2. IL TRADUTTORE DI MAPPE (il pezzo più brutto ma indispensabile)
  /// Quando tiro fuori i dati da Hive, lui me li dà come "Map<dynamic, dynamic>",
  /// cioè una mappa generica dove non garantisce che le etichette siano testo (String).
  /// Però i nostri modelli (fromJson) pretendono per forza "Map<String, dynamic>", sennò esplodono.
  /// Questa funzione prende la mappa e forza tutte le chiavi a diventare String.
  /// Se dentro trova altre mappe o liste (es. gli esercizi dentro una scheda, o le serie
  /// dentro un allenamento), ci entra dentro a catena e traduce anche quelle.
  Map<String, dynamic> _convertiMappa(Map<dynamic, dynamic> raw) {
    return raw.map((key, value) {
      if (value is Map) {
        // Se il valore è un'altra mappa, richiamo me stesso per tradurla
        return MapEntry(key.toString(), _convertiMappa(value));
      } else if (value is List) {
        // Se il valore è una lista, controllo ogni elemento dentro e se è una mappa la traduco
        return MapEntry(
          key.toString(),
          value.map((e) => e is Map ? _convertiMappa(e) : e).toList(),
        );
      }
      // Se è un dato semplice (numero, testo, booleano), lo lascio così com'è
      return MapEntry(key.toString(), value);
    });
  }

  // --- ESERCIZI ---

  /// Legge tutti gli esercizi salvati.
  Future<List<Esercizio>> caricaEsercizi() async {
    final box = await _ottieniBox('esercizi');

    // Se la scatola è vuota (succede solo la primissima volta che apri l'app appena installata),
    // carico la lista degli esercizi predefiniti già pronti nel codice.
    if (box.isEmpty) {
      return List<Esercizio>.from(Esercizio.catalogoIniziale);
    }

    // Altrimenti prendo tutto quello che c'è nella scatola (box.values),
    // lo passo nel traduttore _convertiMappa e lo ritrasformo in veri oggetti Esercizio.
    return box.values
        .map((item) => Esercizio.fromJson(_convertiMappa(item as Map)))
        .toList();
  }

  /// Salva la lista aggiornata degli esercizi.
  Future<void> salvaEsercizi(List<Esercizio> esercizi) async {
    final box = await _ottieniBox('esercizi');

    // Prima svuoto completamente la scatola, così se l'utente ha eliminato un esercizio
    // non resta lì dentro come fantasma.
    await box.clear();

    // Poi ributto dentro tutta la lista nuova in un colpo solo (putAll).
    // Uso l'ID dell'esercizio come etichetta (chiave) e l'esercizio trasformato in mappa come contenuto.
    await box.putAll({
      for (final e in esercizi) e.id: e.toJson(),
    });
  }

  // --- SCHEDE ---

  /// Legge tutte le schede create dall'utente.
  Future<List<SchedaAllenamento>> caricaSchede() async {
    final box = await _ottieniBox('schede');

    // Se non ci sono schede salvate, restituisco semplicemente una lista vuota [].
    if (box.isEmpty) return [];

    // Prendo ogni scheda salvata, traduco la sua mappa (compresi gli esercizi dentro)
    // e ricostruisco l'oggetto SchedaAllenamento.
    return box.values
        .map((item) => SchedaAllenamento.fromJson(_convertiMappa(item as Map)))
        .toList();
  }

  /// Salva tutte le schede dell'utente.
  Future<void> salvaSchede(List<SchedaAllenamento> schede) async {
    final box = await _ottieniBox('schede');
    await box.clear(); // Svuoto la scatola vecchia
    await box.putAll({
      // Ci metto dentro tutte le schede aggiornate (ID scheda -> scheda in formato mappa)
      for (final s in schede) s.id: s.toJson(),
    });
  }

  // --- SESSIONI (STORICO ALLENAMENTI) ---

  /// Legge tutto lo storico degli allenamenti completati.
  Future<List<SessioneAllenamento>> caricaSessioni() async {
    final box = await _ottieniBox('sessioni');

    // All'inizio non hai mai fatto allenamenti, quindi restituisco lista vuota [].
    if (box.isEmpty) return [];

    // Tiro fuori gli allenamenti salvati, traduco le mappe (sessione -> esercizi -> serie)
    // e li ritrasformo in oggetti SessioneAllenamento.
    return box.values
        .map((item) => SessioneAllenamento.fromJson(_convertiMappa(item as Map)))
        .toList();
  }

  /// Salva lo storico degli allenamenti completati.
  Future<void> salvaSessioni(List<SessioneAllenamento> sessioni) async {
    final box = await _ottieniBox('sessioni');
    await box.clear(); // Svuoto lo storico vecchio
    await box.putAll({
      // Riscrivo tutto lo storico aggiornato (ID sessione -> sessione in formato mappa)
      for (final s in sessioni) s.id: s.toJson(),
    });
  }
}