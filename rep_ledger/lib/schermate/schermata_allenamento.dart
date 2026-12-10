// Registra serie, ripetizioni o secondi, peso e salvataggio sessione.
//Si apre sia quando avvii una scheda salvata (precompilando esercizi, serie, pesi e note) sia quando avvii una sessione libera,
// permettendoti di spuntare le serie, modificare pesi/ripetizioni al volo, aggiungere altri esercizi 
//(sempre con i filtri per categoria) e salvare il tutto nello storico

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rep_ledger/l10n/app_localizations.dart';
import 'package:rep_ledger/modelli/esercizio.dart';
import 'package:rep_ledger/modelli/scheda.dart';
import 'package:rep_ledger/modelli/sessione.dart';
import 'package:rep_ledger/providers/allenamento_provider.dart';

/// Schermata dell'allenamento in corso.
/// Se [scheda] viene passata, precarica esercizi, serie, pesi e note della scheda.
/// Se [scheda] è null, avvia una sessione libera vuota da riempire man mano.
class SchermataAllenamento extends StatefulWidget {
  final SchedaAllenamento? scheda;

  const SchermataAllenamento({super.key, this.scheda});

  @override
  State<SchermataAllenamento> createState() => _SchermataAllenamentoState();
}

class _SchermataAllenamentoState extends State<SchermataAllenamento> {
  // Lista degli esercizi e delle relative serie registrate durante questa sessione
  final List<EsercizioSessione> _eserciziSvolti = [];

  // Mappa opzionale per mostrare pausa e note della scheda accanto all'esercizio
  final Map<String, EsercizioScheda> _infoScheda = {};

  @override
  void initState() {
    super.initState();
    // Se l'allenamento parte da una scheda, generiamo subito le righe delle serie
    if (widget.scheda != null) {
      for (final esScheda in widget.scheda!.esercizi) {
        _infoScheda[esScheda.esercizioId] = esScheda;

        final serieIniziali = List.generate(esScheda.serie, (i) {
          return SerieRegistrata(
            numeroSerie: i + 1,
            valoreEseguito: esScheda.valoreTarget,
            pesoUsatoKg: esScheda.pesoKg,
            completata: false,
          );
        });

        _eserciziSvolti.add(
          EsercizioSessione(
            esercizioId: esScheda.esercizioId,
            serie: serieIniziali,
          ),
        );
      }
    }
  }

  /// Apre un dialog con filtri per categoria per aggiungere un esercizio al volo.
  Future<void> _aggiungiEsercizioAlVolo() async {
    final esercizioScelto = await showDialog<Esercizio>(
      context: context,
      builder: (_) => const _DialogScegliEsercizio(),
    );

    if (esercizioScelto == null) return;

    final isTempo = esercizioScelto.tipoMisura == TipoMisura.tempo;
    setState(() {
      _eserciziSvolti.add(
        EsercizioSessione(
          esercizioId: esercizioScelto.id,
          serie: [
            // Crea subito una prima serie pronta da compilare
            SerieRegistrata(
              numeroSerie: 1,
              valoreEseguito: isTempo ? 60 : 10,
              pesoUsatoKg: 0.0,
            ),
          ],
        ),
      );
    });
  }

  /// Aggiunge una nuova serie in fondo a un esercizio copiando i valori dell'ultima.
  void _aggiungiSerie(EsercizioSessione esercizioSessione, bool isTempo) {
    final ultima = esercizioSessione.serie.isNotEmpty
        ? esercizioSessione.serie.last
        : null;

    setState(() {
      esercizioSessione.serie.add(
        SerieRegistrata(
          numeroSerie: esercizioSessione.serie.length + 1,
          valoreEseguito: ultima?.valoreEseguito ?? (isTempo ? 60 : 10),
          pesoUsatoKg: ultima?.pesoUsatoKg ?? 0.0,
        ),
      );
    });
  }

  /// Salva l'intera sessione nello storico tramite AllenamentoProvider e torna indietro.
  Future<void> _terminaESalva(AppLocalizations l10n) async {
    if (_eserciziSvolti.isEmpty) return;

    final sessione = SessioneAllenamento(
      id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
      titolo: widget.scheda?.nome ?? l10n.sessioneLibera,
      data: DateTime.now(),
      esercizi: _eserciziSvolti,
    );

    await context.read<AllenamentoProvider>().salvaSessione(sessione);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.allenamentoSalvato)),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<AllenamentoProvider>();
    final titolo = widget.scheda?.nome ?? l10n.sessioneLibera;

    return Scaffold(
      appBar: AppBar(
        title: Text(titolo),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _eserciziSvolti.isEmpty
                  ? null
                  : () => _terminaESalva(l10n),
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.terminaAllenamento),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _aggiungiEsercizioAlVolo,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.aggiungiEsercizio),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _eserciziSvolti.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.nessunEsercizioAllenamento,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: _eserciziSvolti.length,
                  itemBuilder: (context, indexEs) {
                    final esSessione = _eserciziSvolti[indexEs];
                    final esercizio =
                        provider.trovaEsercizioPerId(esSessione.esercizioId);
                    final infoPiano = _infoScheda[esSessione.esercizioId];
                    final isTempo = esercizio?.tipoMisura == TipoMisura.tempo;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Intestazione esercizio + tasto rimuovi
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    esercizio?.nome ?? esSessione.esercizioId,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    setState(
                                        () => _eserciziSvolti.removeAt(indexEs));
                                  },
                                ),
                              ],
                            ),

                            // Se proviene da una scheda, mostra pausa e note
                            if (infoPiano != null) ...[
                              Text(
                                '${l10n.labelPausaSec}: ${infoPiano.pausaSecondi}s'
                                '${infoPiano.note.isNotEmpty ? ' • ${infoPiano.note}' : ''}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                              ),
                              const SizedBox(height: 8),
                            ],

                            const Divider(),

                            // Righe delle singole serie
                            ...List.generate(esSessione.serie.length, (iSerie) {
                              final serie = esSessione.serie[iSerie];
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    // Numero serie
                                    SizedBox(
                                      width: 32,
                                      child: Text(
                                        '#${iSerie + 1}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),

                                    // Campo Peso (kg)
                                    Expanded(
                                      child: TextFormField(
                                        initialValue:
                                            serie.pesoUsatoKg.toString(),
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        decoration: InputDecoration(
                                          labelText: l10n.labelPesoKg,
                                          isDense: true,
                                        ),
                                        onChanged: (val) {
                                          serie.pesoUsatoKg = double.tryParse(
                                                  val.replaceAll(',', '.')) ??
                                              0.0;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Campo Ripetizioni o Secondi
                                    Expanded(
                                      child: TextFormField(
                                        initialValue:
                                            serie.valoreEseguito.toString(),
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          labelText: isTempo
                                              ? l10n.labelSec
                                              : l10n.labelRep,
                                          isDense: true,
                                        ),
                                        onChanged: (val) {
                                          serie.valoreEseguito =
                                              int.tryParse(val) ?? 0;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 4),

                                    // Checkbox serie completata
                                    Checkbox(
                                      value: serie.completata,
                                      onChanged: (fatta) {
                                        setState(() {
                                          serie.completata = fatta ?? false;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              );
                            }),

                            // Pulsante "+ Aggiungi serie"
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: () =>
                                    _aggiungiSerie(esSessione, isTempo),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: Text(l10n.aggiungiSerie),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

/// Dialog rapido con filtro muscolare per scegliere un esercizio durante la sessione.
class _DialogScegliEsercizio extends StatefulWidget {
  const _DialogScegliEsercizio();

  @override
  State<_DialogScegliEsercizio> createState() => _DialogScegliEsercizioState();
}

class _DialogScegliEsercizioState extends State<_DialogScegliEsercizio> {
  CategoriaEsercizio? _categoriaFiltro;

  String _etichettaCategoria(CategoriaEsercizio cat, AppLocalizations l10n) {
    return switch (cat) {
      CategoriaEsercizio.petto => l10n.catPetto,
      CategoriaEsercizio.schiena => l10n.catSchiena,
      CategoriaEsercizio.gambe => l10n.catGambe,
      CategoriaEsercizio.spalle => l10n.catSpalle,
      CategoriaEsercizio.braccia => l10n.catBraccia,
      CategoriaEsercizio.addome => l10n.catAddome,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tutti = context.read<AllenamentoProvider>().esercizi;
    final filtrati = _categoriaFiltro == null
        ? tutti
        : tutti.where((e) => e.categoria == _categoriaFiltro).toList();

    return AlertDialog(
      title: Text(l10n.selezionaEsercizio),
      content: SizedBox(
        width: 400,
        height: 360,
        child: Column(
          children: [
            // Barra filtri per categoria
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(l10n.catTutte),
                      selected: _categoriaFiltro == null,
                      onSelected: (_) =>
                          setState(() => _categoriaFiltro = null),
                    ),
                  ),
                  ...CategoriaEsercizio.values.map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(_etichettaCategoria(cat, l10n)),
                        selected: _categoriaFiltro == cat,
                        onSelected: (_) =>
                            setState(() => _categoriaFiltro = cat),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Lista esercizi cliccabili
            Expanded(
              child: ListView.builder(
                itemCount: filtrati.length,
                itemBuilder: (context, index) {
                  final es = filtrati[index];
                  final coloreCat = es.categoria.colore;

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: coloreCat.withValues(alpha: 0.16),
                      child: es.categoria.icona(),
                    ),
                    title: Text(
                      es.nome,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: Icon(
                      Icons.add_circle_outline_rounded,
                      color: coloreCat,
                    ),
                    onTap: () => Navigator.of(context).pop(es),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.annulla),
        ),
      ],
    );
  }
}