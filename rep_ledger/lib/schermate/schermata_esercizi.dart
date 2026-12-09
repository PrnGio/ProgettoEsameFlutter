import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rep_ledger/l10n/app_localizations.dart';
import 'package:rep_ledger/modelli/esercizio.dart';
import 'package:rep_ledger/providers/allenamento_provider.dart';

/// Schermata del catalogo esercizi: permette di filtrare per gruppo muscolare
/// e di aggiungere nuovi esercizi personalizzati (a ripetizioni o a tempo).
class SchermataEsercizi extends StatefulWidget {
  const SchermataEsercizi({super.key});

  @override
  State<SchermataEsercizi> createState() => _SchermataEserciziState();
}

class _SchermataEserciziState extends State<SchermataEsercizi> {
  // Se è null, mostra "Tutte" le categorie; altrimenti filtra per quella selezionata
  CategoriaEsercizio? _categoriaSelezionata;

  /// Traduce l'enum CategoriaEsercizio nella stringa nella lingua attiva.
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

  /// Apre la finestra modale per inserire un nuovo esercizio.
  void _apriDialogNuovoEsercizio() {
    showDialog(
      context: context,
      builder: (_) => _DialogNuovoEsercizio(
        categoriaIniziale: _categoriaSelezionata ?? CategoriaEsercizio.petto,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Ascolta AllenamentoProvider: si aggiorna in automatico quando aggiungi/elimini un esercizio
    final provider = context.watch<AllenamentoProvider>();

    // Applica il filtro per categoria se l'utente ne ha selezionata una
    final eserciziFiltrati = _categoriaSelezionata == null
        ? provider.esercizi
        : provider.esercizi
            .where((e) => e.categoria == _categoriaSelezionata)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navEsercizi),
      ),
      // Pulsante fluttuante in basso a destra per creare un esercizio
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _apriDialogNuovoEsercizio,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.nuovoEsercizio),
      ),
      body: Center(
        // Limita la larghezza massima su Web desktop per una lettura comoda
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              // --- BARRA SCORREVOLE DEI FILTRI PER CATEGORIA ---
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    // Chip "Tutte"
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(l10n.catTutte),
                        selected: _categoriaSelezionata == null,
                        onSelected: (_) {
                          setState(() => _categoriaSelezionata = null);
                        },
                      ),
                    ),
                    // Un FilterChip per ciascuna delle 6 categorie muscolari
                    ...CategoriaEsercizio.values.map((categoria) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(_etichettaCategoria(categoria, l10n)),
                          selected: _categoriaSelezionata == categoria,
                          onSelected: (_) {
                            setState(() => _categoriaSelezionata = categoria);
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),

              // --- LISTA DEGLI ESERCIZI ---
              Expanded(
                child: eserciziFiltrati.isEmpty
                    ? Center(child: Text(l10n.nessunEsercizio))
                    : ListView.builder(
                        // Padding extra in fondo per non coprire l'ultimo elemento col tasto '+'
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: eserciziFiltrati.length,
                        itemBuilder: (context, index) {
                          final esercizio = eserciziFiltrati[index];
                          final isTempo = esercizio.tipoMisura == TipoMisura.tempo;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.15),
                                child: Icon(
                                  isTempo
                                      ? Icons.timer_outlined
                                      : Icons.repeat_rounded,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              title: Text(
                                esercizio.nome,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                '${_etichettaCategoria(esercizio.categoria, l10n)} • '
                                '${isTempo ? l10n.tipoTempo : l10n.tipoRipetizioni}',
                              ),
                              // Mostra il cestino SOLO per gli esercizi creati dall'utente
                              trailing: esercizio.isPredefinito
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded),
                                      onPressed: () {
                                        provider.eliminaEsercizio(esercizio.id);
                                      },
                                    ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Finestra di dialogo privata per creare un nuovo esercizio personalizzato.
class _DialogNuovoEsercizio extends StatefulWidget {
  final CategoriaEsercizio categoriaIniziale;

  const _DialogNuovoEsercizio({required this.categoriaIniziale});

  @override
  State<_DialogNuovoEsercizio> createState() => _DialogNuovoEsercizioState();
}

class _DialogNuovoEsercizioState extends State<_DialogNuovoEsercizio> {
  final _controllerNome = TextEditingController();
  late CategoriaEsercizio _categoria;
  TipoMisura _tipoMisura = TipoMisura.ripetizioni;

  @override
  void initState() {
    super.initState();
    _categoria = widget.categoriaIniziale;
  }

  @override
  void dispose() {
    _controllerNome.dispose(); // Libera la memoria del campo di testo alla chiusura
    super.dispose();
  }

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

  void _salva() {
    final nome = _controllerNome.text.trim();
    if (nome.isEmpty) return; // Non salva se il nome è vuoto

    // Chiama il Provider (listen: false perché siamo dentro una funzione, non nel build)
    context.read<AllenamentoProvider>().aggiungiEsercizio(
          nome: nome,
          categoria: _categoria,
          tipoMisura: _tipoMisura,
        );

    Navigator.of(context).pop(); // Chiude la finestra
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.nuovoEsercizio),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Campo nome esercizio
            TextField(
              controller: _controllerNome,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.nomeEsercizioHint,
              ),
            ),
            const SizedBox(height: 16),

            // Scelta categoria tramite ChoiceChip
            Text(
              l10n.selezionaCategoria,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: CategoriaEsercizio.values.map((cat) {
                return ChoiceChip(
                  label: Text(_etichettaCategoria(cat, l10n)),
                  selected: _categoria == cat,
                  onSelected: (_) => setState(() => _categoria = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Scelta Ripetizioni vs Tempo
            Text(
              l10n.selezionaTipo,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            SegmentedButton<TipoMisura>(
              segments: [
                ButtonSegment(
                  value: TipoMisura.ripetizioni,
                  label: Text(l10n.tipoRipetizioni),
                  icon: const Icon(Icons.repeat_rounded),
                ),
                ButtonSegment(
                  value: TipoMisura.tempo,
                  label: Text(l10n.tipoTempo),
                  icon: const Icon(Icons.timer_outlined),
                ),
              ],
              selected: {_tipoMisura},
              onSelectionChanged: (nuovaSelezione) {
                setState(() => _tipoMisura = nuovaSelezione.first);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.annulla),
        ),
        FilledButton(
          onPressed: _salva,
          child: Text(l10n.salva),
        ),
      ],
    );
  }
}