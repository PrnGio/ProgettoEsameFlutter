// Gestisce esercizi, schede, sessione attiva e storico degli allenamenti

import 'package:flutter/material.dart';
import 'package:rep_ledger/modelli/esercizio.dart';
import 'package:rep_ledger/modelli/scheda.dart';
import 'package:rep_ledger/modelli/sessione.dart';
import 'package:rep_ledger/servizi/archivio_locale.dart';

/// Provider centrale per i dati di allenamento (State Management).
/// Estende ChangeNotifier per avvisare la UI quando i dati cambiano.
class AllenamentoProvider extends ChangeNotifier {
  final ArchivioLocale _archivio = ArchivioLocale();

  // Liste private in memoria
  List<Esercizio> _esercizi = [];
  List<SchedaAllenamento> _schede = [];
  List<SessioneAllenamento> _sessioni = [];

  // Getter pubblici in sola lettura (evitano modifiche accidentali dall'esterno)
  List<Esercizio> get esercizi => List.unmodifiable(_esercizi);
  List<SchedaAllenamento> get schede => List.unmodifiable(_schede);
  List<SessioneAllenamento> get sessioni => List.unmodifiable(_sessioni);

  /// Carica tutti i dati salvati dal dispositivo all'avvio dell'app.
  Future<void> caricaTutto() async {
    _esercizi = await _archivio.caricaEsercizi();
    _schede = await _archivio.caricaSchede();
    _sessioni = await _archivio.caricaSessioni();
    _ordinaEsercizi(); // Ordina gli esercizi per categoria e nome
    notifyListeners();
  }

  // --- GESTIONE ESERCIZI ---

  /// Cerca un esercizio nel catalogo tramite il suo ID (utile nelle schede e nei log).
  Esercizio? trovaEsercizioPerId(String id) {
    for (final esercizio in _esercizi) {
      if (esercizio.id == id) return esercizio;
    }
    return null;
  }

  /// Crea un nuovo esercizio personalizzato, aggiorna la UI e salva su disco.
  Future<void> aggiungiEsercizio({
    required String nome,
    required CategoriaEsercizio categoria,
    required TipoMisura tipoMisura,
  }) async {
    final nuovo = Esercizio(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      nome: nome.trim(),
      categoria: categoria,
      tipoMisura: tipoMisura,
      isPredefinito: false,
    );

    _esercizi.add(nuovo);
    _ordinaEsercizi();
    notifyListeners();
    await _archivio.salvaEsercizi(_esercizi);
  }

/// Elimina un esercizio solo se è stato creato dall'utente (non predefinito)
  /// e lo rimuove a cascata da tutte le schede in cui era presente.
  Future<void> eliminaEsercizio(String id) async {
    final prima = _esercizi.length;
    _esercizi.removeWhere((e) => e.id == id && !e.isPredefinito);

    // Se l'esercizio era predefinito (non rimosso), non serve fare altro
    if (_esercizi.length == prima) return;

    // Rimuove eventuali riferimenti all'esercizio eliminato da tutte le schede
    bool schedeModificate = false;
    for (final scheda in _schede) {
      final lenPrima = scheda.esercizi.length;
      scheda.esercizi.removeWhere((voce) => voce.esercizioId == id);
      if (scheda.esercizi.length != lenPrima) {
        schedeModificate = true;
      }
    }

    notifyListeners();

    await _archivio.salvaEsercizi(_esercizi);
    if (schedeModificate) {
      await _archivio.salvaSchede(_schede);
    }
  }

  // --- GESTIONE SCHEDE ---

  /// Aggiunge una nuova scheda oppure aggiorna una scheda esistente con lo stesso ID.
  Future<void> salvaScheda(SchedaAllenamento scheda) async {
    final indiceEsistente = _schede.indexWhere((s) => s.id == scheda.id);

    if (indiceEsistente >= 0) {
      // Modifica di una scheda già presente
      _schede[indiceEsistente] = scheda;
    } else {
      // Inserimento di una nuova scheda
      _schede.add(scheda);
    }

    notifyListeners();
    await _archivio.salvaSchede(_schede);
  }

  /// Elimina una scheda salvata.
  Future<void> eliminaScheda(String id) async {
    _schede.removeWhere((s) => s.id == id);
    notifyListeners();
    await _archivio.salvaSchede(_schede);
  }

  // --- GESTIONE SESSIONI (STORICO) ---

  /// Registra una sessione completata in cima allo storico (la più recente per prima).
  Future<void> salvaSessione(SessioneAllenamento sessione) async {
    _sessioni.insert(0, sessione);
    notifyListeners();
    await _archivio.salvaSessioni(_sessioni);
  }

  /// Elimina una sessione dallo storico.
  Future<void> eliminaSessione(String id) async {
    _sessioni.removeWhere((s) => s.id == id);
    notifyListeners();
    await _archivio.salvaSessioni(_sessioni);
  }

  /// Ordina gli esercizi seguendo l'ordine dei distretti muscolari (Petto -> Addome)
  /// e in ordine alfabetico a parità di categoria.
  void _ordinaEsercizi() {
    _esercizi.sort((a, b) {
      final confrontoCategoria = a.categoria.index.compareTo(b.categoria.index);
      if (confrontoCategoria != 0) return confrontoCategoria;
      return a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
    });
  }
}
