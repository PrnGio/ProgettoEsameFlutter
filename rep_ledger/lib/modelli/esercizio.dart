// Definisce le categorie muscolari, il tipo di misura (ripetizioni o tempo in secondi),
// la classe Esercizio e la lista degli esercizi predefiniti già pronti all'avvio

enum CategoriaEsercizio {
  petto,
  schiena,
  gambe,
  spalle,
  braccia,
  addome,
}

enum TipoMisura {
  ripetizioni,
  tempo,
}

class Esercizio {
  final String id;
  final String nome;
  final CategoriaEsercizio categoria;
  final TipoMisura tipoMisura;
  final bool isPredefinito;

  const Esercizio({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.tipoMisura,
    this.isPredefinito = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'categoria': categoria.name,
        'tipoMisura': tipoMisura.name,
        'isPredefinito': isPredefinito,
      };

  factory Esercizio.fromJson(Map<String, dynamic> json) {
    return Esercizio(
      id: json['id'] as String,
      nome: json['nome'] as String,
      categoria: CategoriaEsercizio.values.firstWhere(
        (c) => c.name == json['categoria'],
        orElse: () => CategoriaEsercizio.petto,
      ),
      tipoMisura: TipoMisura.values.firstWhere(
        (t) => t.name == json['tipoMisura'],
        orElse: () => TipoMisura.ripetizioni,
      ),
      isPredefinito: json['isPredefinito'] as bool? ?? false,
    );
  }

  /// Catalogo iniziale precaricato al primo avvio dell'app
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
