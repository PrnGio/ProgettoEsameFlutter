/// Contiene EsercizioScheda (i parametri target: serie, rep o secondi, peso, pausa e note) 
/// e SchedaAllenamento (nome della scheda più la lista degli esercizi)


/// Rappresenta una riga dentro una scheda di allenamento (i valori obiettivo).
class EsercizioScheda {
  final String esercizioId; // Collegamento all'ID dell'Esercizio nel catalogo
  final int serie; // serie da eseguire
  final int valoreTarget; // rep o sec se è a tempo
  final double pesoKg; // Carico consigliato in kg
  final int pausaSecondi; // Recupero 
  final String note; // appunti

  const EsercizioScheda({
    required this.esercizioId,
    required this.serie,
    required this.valoreTarget,
    this.pesoKg = 0.0,
    this.pausaSecondi = 90,
    this.note = '',
  });

  /// Converte i parametri dell'esercizio in Mappa JSON.
  Map<String, dynamic> toJson() => {
        'esercizioId': esercizioId,
        'serie': serie,
        'valoreTarget': valoreTarget,
        'pesoKg': pesoKg,
        'pausaSecondi': pausaSecondi,
        'note': note,
      };

  /// Ricostruisce EsercizioScheda da una Mappa JSON.
  factory EsercizioScheda.fromJson(Map<String, dynamic> json) {
    return EsercizioScheda(
      esercizioId: json['esercizioId'] as String,
      serie: json['serie'] as int? ?? 3,
      valoreTarget: json['valoreTarget'] as int? ?? 10,
      // '(json['pesoKg'] as num?)?.toDouble()' gestisce sia interi (60) sia decimali (60.5)
      pesoKg: (json['pesoKg'] as num?)?.toDouble() ?? 0.0,
      pausaSecondi: json['pausaSecondi'] as int? ?? 90,
      note: json['note'] as String? ?? '',
    );
  }
}

/// Rappresenta un'intera scheda salvata dall'utente.
class SchedaAllenamento {
  final String id; // Identificativo univoco della scheda
  final String nome; // Nome assegnato dall'utente (es. "Push Day")
  final List<EsercizioScheda> esercizi; // Elenco ordinato degli esercizi della scheda

  const SchedaAllenamento({
    required this.id,
    required this.nome,
    required this.esercizi,
  });

  /// Converte la scheda e tutta la sua lista di esercizi in JSON.
  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        // Trasforma ogni EsercizioScheda della lista in una Mappa JSON
        'esercizi': esercizi.map((e) => e.toJson()).toList(),
      };

  /// Ricostruisce la scheda completa partendo dal JSON salvato.
  factory SchedaAllenamento.fromJson(Map<String, dynamic> json) {
    final lista = json['esercizi'] as List<dynamic>? ?? [];
    return SchedaAllenamento(
      id: json['id'] as String,
      nome: json['nome'] as String,
      // Riconverte ogni elemento della lista JSON in un oggetto EsercizioScheda
      esercizi: lista
          .map((item) => EsercizioScheda.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}