// Definisce le categorie muscolari, il tipo di misura (ripetizioni o tempo in secondi),
// la classe Esercizio e la lista degli esercizi predefiniti già pronti all'avvio
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
enum CategoriaEsercizio {
  petto,
  schiena,
  gambe,
  spalle,
  braccia,
  addome,
}

/// Stabilisce se l'esercizio si misura a ripetizioni (es. Panca) o a secondi (es. Plank)
enum TipoMisura {
  ripetizioni,
  tempo,
}

/// Rappresenta un singolo esercizio presente nel catalogo dell'app
class Esercizio {
  final String id; // Identificativo univoco (es. 'es_1' o timestamp)
  final String nome; // Nome visualizzato (es. 'Panca piana bilanciere')
  final CategoriaEsercizio categoria; // Gruppo muscolare di appartenenza
  final TipoMisura tipoMisura; // Ripetizioni oppure tempo in secondi
  final bool isPredefinito; // True se fa parte del catalogo base, False se creato dall'utente

  /// Costruttore della classe: 'required' obbliga a passare i campi essenziali.
  const Esercizio({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.tipoMisura,
    this.isPredefinito = false, // Valore di default se non specificato
  });

  /// SERIALIZZAZIONE: trasforma l'oggetto Dart in una Mappa (chiave-valore)
  /// pronta per essere salvata come testo JSON in SharedPreferences.
  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'categoria': categoria.name, // Converte l'enum in stringa (es. 'petto')
        'tipoMisura': tipoMisura.name, // Converte l'enum in stringa (es. 'ripetizioni')
        'isPredefinito': isPredefinito,
      };

  /// DESERIALIZZAZIONE: costruttore 'factory' che ricostruisce l'oggetto Esercizio
  /// partendo da una Mappa letta dal salvataggio locale.
  factory Esercizio.fromJson(Map<String, dynamic> json) {
    return Esercizio(
      id: json['id'] as String,
      nome: json['nome'] as String,
      // Cerca l'enum corrispondente alla stringa salvata; 'orElse' evita crash se non lo trova
      categoria: CategoriaEsercizio.values.firstWhere(
        (c) => c.name == json['categoria'],
        orElse: () => CategoriaEsercizio.petto,
      ),
      tipoMisura: TipoMisura.values.firstWhere(
        (t) => t.name == json['tipoMisura'],
        orElse: () => TipoMisura.ripetizioni,
      ),
      // '?? false' assegna false se il campo nel JSON fosse nullo
      isPredefinito: json['isPredefinito'] as bool? ?? false,
    );
  }

  /// Lista statica (condivisa da tutta l'app) con gli esercizi già pronti al primo avvio.
  static const List<Esercizio> catalogoIniziale = [
    // Petto
    Esercizio(id: 'es_1', nome: 'Panca piana bilanciere', categoria: CategoriaEsercizio.petto, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    Esercizio(id: 'es_2', nome: 'Panca inclinata manubri', categoria: CategoriaEsercizio.petto, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    Esercizio(id: 'es_3', nome: 'Croci ai cavi', categoria: CategoriaEsercizio.petto, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    // Schiena
    Esercizio(id: 'es_4', nome: 'Trazioni alla sbarra', categoria: CategoriaEsercizio.schiena, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    Esercizio(id: 'es_5', nome: 'Lat machine', categoria: CategoriaEsercizio.schiena, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    Esercizio(id: 'es_6', nome: 'Rematore con bilanciere', categoria: CategoriaEsercizio.schiena, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    // Gambe
    Esercizio(id: 'es_7', nome: 'Squat con bilanciere', categoria: CategoriaEsercizio.gambe, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    Esercizio(id: 'es_8', nome: 'Leg press', categoria: CategoriaEsercizio.gambe, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    Esercizio(id: 'es_9', nome: 'Affondi con manubri', categoria: CategoriaEsercizio.gambe, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    // Spalle
    Esercizio(id: 'es_10', nome: 'Military press', categoria: CategoriaEsercizio.spalle, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    Esercizio(id: 'es_11', nome: 'Alzate laterali', categoria: CategoriaEsercizio.spalle, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    // Braccia
    Esercizio(id: 'es_12', nome: 'Curl con bilanciere', categoria: CategoriaEsercizio.braccia, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    Esercizio(id: 'es_13', nome: 'Pushdown tricipiti', categoria: CategoriaEsercizio.braccia, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
    // Addome
    Esercizio(id: 'es_14', nome: 'Plank', categoria: CategoriaEsercizio.addome, tipoMisura: TipoMisura.tempo, isPredefinito: true),
    Esercizio(id: 'es_15', nome: 'Crunch a terra', categoria: CategoriaEsercizio.addome, tipoMisura: TipoMisura.ripetizioni, isPredefinito: true),
  ];
}
/// Associa colore e icona dedicata a ciascun distretto muscolare.
extension StileCategoria on CategoriaEsercizio {
  Color get colore => switch (this) {
        CategoriaEsercizio.petto => const Color(0xFFEF4444),   // Rosso
        CategoriaEsercizio.schiena => const Color(0xFF3B82F6), // Blu
        CategoriaEsercizio.gambe => const Color(0xFF10B981),   // Verde
        CategoriaEsercizio.spalle => const Color(0xFFF97316),  // Arancio
        CategoriaEsercizio.braccia => const Color(0xFFA855F7), // Viola
        CategoriaEsercizio.addome => const Color(0xFF06B6D4),  // Ciano
      };

  Widget icona({double size = 22}) {
    final datiIcona = switch (this) {
      CategoriaEsercizio.petto => HugeIcons.strokeRoundedBodyArmor,
      CategoriaEsercizio.schiena => HugeIcons.strokeRoundedBackMuscleBody,
      CategoriaEsercizio.gambe => HugeIcons.strokeRoundedBodyPartLeg,
      CategoriaEsercizio.spalle => HugeIcons.strokeRoundedShoulder,
      CategoriaEsercizio.braccia => HugeIcons.strokeRoundedBodyPartMuscle,
      CategoriaEsercizio.addome => HugeIcons.strokeRoundedBodyPartSixPack,
    };

    return HugeIcon(
      icon: datiIcona,
      color: colore,
      size: size,
    );
  }
}