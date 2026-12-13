// Elenca le schede e permette di crearle o modificarle.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rep_ledger/l10n/app_localizations.dart';
import 'package:rep_ledger/modelli/esercizio.dart';
import 'package:rep_ledger/modelli/scheda.dart';
import 'package:rep_ledger/providers/allenamento_provider.dart';

/// Schermata principale delle schede: mostra l'elenco delle schede create
/// (vuota all'avvio) e permette di crearne di nuove, modificarle o eliminarle.
class SchermataSchede extends StatelessWidget {
  const SchermataSchede({super.key});

  /// Apre la pagina per creare una nuova scheda o modificarne una esistente.
  void _apriEditorScheda(BuildContext context, [SchedaAllenamento? scheda]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _PaginaEditorScheda(schedaEsistente: scheda),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AllenamentoProvider>();
    final schede = provider.schede;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSchede)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _apriEditorScheda(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.nuovaScheda),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: schede.isEmpty
              // Stato vuoto iniziale prima che l'utente crei una scheda
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.list_alt_rounded,
                        size: 56,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.nessunaScheda,
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.nessunaSchedaDesc,
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              // Lista delle schede salvate
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: schede.length,
                  itemBuilder: (context, index) {
                    final scheda = schede[index];

                    // Crea un'anteprima testuale con i nomi degli esercizi della scheda
                    final nomiEsercizi = scheda.esercizi
                        .map((es) => provider.trovaEsercizioPerId(es.esercizioId)?.nome ?? '')
                        .where((nome) => nome.isNotEmpty)
                        .join(' • ');

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        onTap: () => _apriEditorScheda(context, scheda),
                        title: Text(
                          scheda.nome,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            nomiEsercizi.isEmpty
                                ? '0 ${l10n.navEsercizi.toLowerCase()}'
                                : '${scheda.esercizi.length} ${l10n.navEsercizi.toLowerCase()} — $nomiEsercizi',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _apriEditorScheda(context, scheda),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () => provider.eliminaScheda(scheda.id),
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

/// Pagina secondaria per creare o modificare una singola scheda e i suoi esercizi.
class _PaginaEditorScheda extends StatefulWidget {
  final SchedaAllenamento? schedaEsistente;

  const _PaginaEditorScheda({this.schedaEsistente});

  @override
  State<_PaginaEditorScheda> createState() => _PaginaEditorSchedaState();
}

class _PaginaEditorSchedaState extends State<_PaginaEditorScheda> {
  late final TextEditingController _controllerNome;
  late List<EsercizioScheda> _eserciziScheda;

  @override
  void initState() {
    super.initState();
    _controllerNome = TextEditingController(
      text: widget.schedaEsistente?.nome ?? '',
    );
    // Copia modificabile della lista degli esercizi
    _eserciziScheda = List<EsercizioScheda>.from(
      widget.schedaEsistente?.esercizi ?? [],
    );
  }

  @override
  void dispose() {
    _controllerNome.dispose();
    super.dispose();
  }

  /// Apre il dialog per aggiungere un nuovo esercizio o modificarne uno già inserito.
  Future<void> _configuraEsercizio({int? indiceModifica}) async {
    final risultato = await showDialog<EsercizioScheda>(
      context: context,
      builder: (_) => _DialogEsercizioScheda(
        esistente: indiceModifica != null ? _eserciziScheda[indiceModifica] : null,
      ),
    );

    if (risultato == null) return;

    setState(() {
      if (indiceModifica != null) {
        _eserciziScheda[indiceModifica] = risultato;
      } else {
        _eserciziScheda.add(risultato);
      }
    });
  }

  /// Salva la scheda tramite AllenamentoProvider e torna alla lista.
  Future<void> _salvaScheda() async {
    final nome = _controllerNome.text.trim();
    if (nome.isEmpty || _eserciziScheda.isEmpty) return;

    final scheda = SchedaAllenamento(
      id: widget.schedaEsistente?.id ?? 'scheda_${DateTime.now().millisecondsSinceEpoch}',
      nome: nome,
      esercizi: _eserciziScheda,
    );

    await context.read<AllenamentoProvider>().salvaScheda(scheda);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<AllenamentoProvider>();
    final isModifica = widget.schedaEsistente != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isModifica ? l10n.modificaScheda : l10n.nuovaScheda),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _salvaScheda,
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.salva),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Nome della scheda
              TextField(
                controller: _controllerNome,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.nomeSchedaHint,
                  prefixIcon: const Icon(Icons.edit_note_rounded),
                ),
              ),
              const SizedBox(height: 16),

              // Elenco degli esercizi inseriti nella scheda
              ...List.generate(_eserciziScheda.length, (index) {
                final item = _eserciziScheda[index];
                final esercizio = provider.trovaEsercizioPerId(item.esercizioId);
                final isTempo = esercizio?.tipoMisura == TipoMisura.tempo;
                final unita = isTempo ? 'sec' : 'rep';

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    onTap: esercizio == null //protegge schede gia salvate in hive prima della modifica del provider per evitare crash
                        ? null
                        : () => _configuraEsercizio(indiceModifica: index),
                    title: Text(
                      esercizio?.nome ?? 'Esercizio rimosso',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          '${item.serie} × ${item.valoreTarget} $unita'
                          '${item.pesoKg > 0 ? ' • ${item.pesoKg} kg' : ''}'
                          ' • ${l10n.labelPausaSec}: ${item.pausaSecondi}s',
                        ),
                        if (item.note.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              item.note,
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        setState(() => _eserciziScheda.removeAt(index));
                      },
                    ),
                  ),
                );
              }),

              const SizedBox(height: 8),

              // Pulsante per aggiungere un esercizio alla scheda
              OutlinedButton.icon(
                onPressed: () => _configuraEsercizio(),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.aggiungiEsercizio),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Finestra per impostare serie, rep/sec, peso, pausa e note di un esercizio.
class _DialogEsercizioScheda extends StatefulWidget {
  final EsercizioScheda? esistente;

  const _DialogEsercizioScheda({this.esistente});

  @override
  State<_DialogEsercizioScheda> createState() => _DialogEsercizioSchedaState();
}

class _DialogEsercizioSchedaState extends State<_DialogEsercizioScheda> {
  CategoriaEsercizio? _categoriaFiltro; // null = mostra "Tutte" le categorie
  late String _esercizioId;
  late final TextEditingController _ctrlSerie;
  late final TextEditingController _ctrlTarget;
  late final TextEditingController _ctrlPeso;
  late final TextEditingController _ctrlPausa;
  late final TextEditingController _ctrlNote;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AllenamentoProvider>();
    final idEsistente = widget.esistente?.esercizioId; //Controlla che l'ID passato da widget.esistente esista ancora nel catalogo prima di assegnarlo a _esercizioId, ripiegando altrimenti sul primo esercizio disponibile
    final esisteAncora =
        idEsistente != null && provider.trovaEsercizioPerId(idEsistente) != null;

    _esercizioId = esisteAncora ? idEsistente : provider.esercizi.first.id;

    // Se stiamo modificando un esercizio esistente, preselezioniamo la sua categoria
    if (widget.esistente != null) {
      _categoriaFiltro =
          provider.trovaEsercizioPerId(widget.esistente!.esercizioId)?.categoria;
    }

    _ctrlSerie = TextEditingController(
      text: (widget.esistente?.serie ?? 3).toString(),
    );
    _ctrlTarget = TextEditingController(
      text: (widget.esistente?.valoreTarget ?? 10).toString(),
    );
    _ctrlPeso = TextEditingController(
      text: (widget.esistente?.pesoKg ?? 0).toString(),
    );
    _ctrlPausa = TextEditingController(
      text: (widget.esistente?.pausaSecondi ?? 90).toString(),
    );
    _ctrlNote = TextEditingController(
      text: widget.esistente?.note ?? '',
    );
  }

  @override
  void dispose() {
    _ctrlSerie.dispose();
    _ctrlTarget.dispose();
    _ctrlPeso.dispose();
    _ctrlPausa.dispose();
    _ctrlNote.dispose();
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

  /// Cambia il filtro categoria e seleziona automaticamente il primo esercizio valido
  /// della nuova lista per evitare errori nel menu a tendina.
  void _cambiaFiltro(
    CategoriaEsercizio? nuovaCat,
    List<Esercizio> tuttiGliEsercizi,
  ) {
    final filtrati = nuovaCat == null
        ? tuttiGliEsercizi
        : tuttiGliEsercizi.where((e) => e.categoria == nuovaCat).toList();

    setState(() {
      _categoriaFiltro = nuovaCat;
      if (filtrati.isNotEmpty && !filtrati.any((e) => e.id == _esercizioId)) {
        final primo = filtrati.first;
        _esercizioId = primo.id;
        if (widget.esistente == null) {
          _ctrlTarget.text = primo.tipoMisura == TipoMisura.tempo ? '60' : '10';
        }
      }
    });
  }

  void _conferma() {
    final risultato = EsercizioScheda(
      esercizioId: _esercizioId,
      serie: int.tryParse(_ctrlSerie.text) ?? 3,
      valoreTarget: int.tryParse(_ctrlTarget.text) ?? 10,
      pesoKg: double.tryParse(_ctrlPeso.text.replaceAll(',', '.')) ?? 0.0,
      pausaSecondi: int.tryParse(_ctrlPausa.text) ?? 90,
      note: _ctrlNote.text.trim(),
    );
    Navigator.of(context).pop(risultato);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<AllenamentoProvider>();

    // Filtra gli esercizi in base al chip selezionato
    final eserciziFiltrati = _categoriaFiltro == null
        ? provider.esercizi
        : provider.esercizi
            .where((e) => e.categoria == _categoriaFiltro)
            .toList();

    final esercizioAttivo = provider.trovaEsercizioPerId(_esercizioId);
    final isTempo = esercizioAttivo?.tipoMisura == TipoMisura.tempo;

    final isDesktop = MediaQuery.sizeOf(context).width >= 600;
    final filtri = <Widget>[
      ChoiceChip(
        label: Text(l10n.catTutte),
        selected: _categoriaFiltro == null,
        onSelected: (_) => _cambiaFiltro(null, provider.esercizi),
      ),
      ...CategoriaEsercizio.values.map((cat) {
        return ChoiceChip(
          label: Text(_etichettaCategoria(cat, l10n)),
          selected: _categoriaFiltro == cat,
          onSelected: (_) => _cambiaFiltro(cat, provider.esercizi),
        );
      }),
    ];

    return AlertDialog(
      title: Text(l10n.aggiungiEsercizio),
      content: SizedBox(
        width: 400, // Larghezza comoda sia su telefono sia su Web
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- FILTRI RAPIDI PER CATEGORIA (Griglia su PC, scorrimento su mobile) ---
              if (isDesktop)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: filtri,
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: filtri
                        .map((chip) => Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: chip,
                            ))
                        .toList(),
                  ),
                ),
              const SizedBox(height: 12),

              // --- MENU A TENDINA FILTRATO ---
              // La ValueKey aggiorna visivamente il campo quando cambia la categoria
              DropdownButtonFormField<String>(
                key: ValueKey(_esercizioId),
                initialValue: _esercizioId,
                isExpanded: true,
                // Uniforma il menu aperto allo stile delle Card dell'app
                dropdownColor: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(12),
                elevation: 2,
                menuMaxHeight: 300,
                decoration:
                    InputDecoration(labelText: l10n.selezionaEsercizio),
                items: eserciziFiltrati.map((es) {
                  return DropdownMenuItem(
                    value: es.id,
                    child: Text(es.nome, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (nuovoId) {
                  if (nuovoId == null) return;
                  setState(() {
                    _esercizioId = nuovoId;
                    final scelto = provider.trovaEsercizioPerId(nuovoId);
                    if (scelto?.tipoMisura == TipoMisura.tempo &&
                        widget.esistente == null) {
                      _ctrlTarget.text = '60';
                    }
                  });
                },
              ),
              const SizedBox(height: 12),

              // Riga 1: Serie e Ripetizioni (oppure Secondi se a tempo)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrlSerie,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.labelSerie),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _ctrlTarget,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: isTempo ? l10n.labelSec : l10n.labelRep,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Riga 2: Peso (kg) e Pausa (sec)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrlPeso,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: l10n.labelPesoKg),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _ctrlPausa,
                      keyboardType: TextInputType.number,
                      decoration:
                          InputDecoration(labelText: l10n.labelPausaSec),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Riga 3: Note libere
              TextField(
                controller: _ctrlNote,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.labelNote,
                  hintText: l10n.noteHint,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.annulla),
        ),
        FilledButton(
          onPressed: _conferma,
          child: Text(l10n.salva),
        ),
      ],
    );
  }
}