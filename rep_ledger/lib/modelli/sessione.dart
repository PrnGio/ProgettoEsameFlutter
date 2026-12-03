/// Definisce sessione di allenamento e serie registrate con JSON

/// rappresenta il log di una singola serie durante l'allenamento attivo
/// stra importante i campi non sono 'final' perché l'utente li modifica in tempo reale mentre si allena
class SerieRegistrata {
  final int numeroSerie; // numero progressivo final perchè non deve essere modificato (1, 2, 3...)
  int valoreEseguito; // Ripetizioni o secondi realmente completati
  double pesoUsatoKg; // Peso effettivamente sollevato in quella serie
  bool completata; // Stato della spunta (fatta / da fare)

  SerieRegistrata({
    required this.numeroSerie,
    required this.valoreEseguito,
    this.pesoUsatoKg = 0.0,
    this.completata = false,
  });

  /// Converte la singola serie in Mappa JSON.
  Map<String, dynamic> toJson() => {
        'numeroSerie': numeroSerie,
        'valoreEseguito': valoreEseguito,
        'pesoUsatoKg': pesoUsatoKg,
        'completata': completata,
      };

  /// Ricostruisce SerieRegistrata da una Mappa JSON.
  factory SerieRegistrata.fromJson(Map<String, dynamic> json) {
    return SerieRegistrata(
      numeroSerie: json['numeroSerie'] as int? ?? 1,
      valoreEseguito: json['valoreEseguito'] as int? ?? 0,
      pesoUsatoKg: (json['pesoUsatoKg'] as num?)?.toDouble() ?? 0.0,
      completata: json['completata'] as bool? ?? false,
    );
  }
}

/// Raggruppa tutte le serie svolte per un determinato esercizio dentro una sessione.
class EsercizioSessione {
  final String esercizioId; // Riferimento all'esercizio svolto
  final List<SerieRegistrata> serie; // Lista delle serie registrate per questo esercizio

  const EsercizioSessione({
    required this.esercizioId,
    required this.serie,
  });

  /// Converte l'esercizio svolto e le sue serie in JSON.
  Map<String, dynamic> toJson() => {
        'esercizioId': esercizioId,
        'serie': serie.map((s) => s.toJson()).toList(),
      };

  /// Ricostruisce EsercizioSessione da JSON.
  factory EsercizioSessione.fromJson(Map<String, dynamic> json) {
    final lista = json['serie'] as List<dynamic>? ?? [];
    return EsercizioSessione(
      esercizioId: json['esercizioId'] as String,
      serie: lista
          .map((item) => SerieRegistrata.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Rappresenta un'intera sessione di allenamento completata e salvata nello storico.
class SessioneAllenamento {
  final String id; // Identificativo univoco della sessione
  final String titolo; // Nome della scheda usata oppure "Sessione libera"
  final DateTime data; // Data e ora in cui è stato concluso l'allenamento
  final List<EsercizioSessione> esercizi; // Tutti gli esercizi registrati nella sessione

  const SessioneAllenamento({
    required this.id,
    required this.titolo,
    required this.data,
    required this.esercizi,
  });

  /// Converte l'intera sessione in JSON (inclusa la data in formato testo standard ISO-8601).
  Map<String, dynamic> toJson() => {
        'id': id,
        'titolo': titolo,
        'data': data.toIso8601String(),
        'esercizi': esercizi.map((e) => e.toJson()).toList(),
      };

  /// Ricostruisce la sessione completa dal JSON salvato nello storico.
  factory SessioneAllenamento.fromJson(Map<String, dynamic> json) {
    final lista = json['esercizi'] as List<dynamic>? ?? [];
    return SessioneAllenamento(
      id: json['id'] as String,
      titolo: json['titolo'] as String,
      // Riconverte la stringa ISO-8601 in oggetto DateTime
      data: DateTime.tryParse(json['data'] as String? ?? '') ?? DateTime.now(),
      esercizi: lista
          .map((item) => EsercizioSessione.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}