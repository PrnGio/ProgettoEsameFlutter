// Mostra frase motivazionale, avvio rapido e ultimi allenamenti.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rep_ledger/l10n/app_localizations.dart';
import 'package:rep_ledger/modelli/scheda.dart';
import 'package:rep_ledger/providers/allenamento_provider.dart';
import 'package:rep_ledger/providers/impostazioni_provider.dart';
import 'package:rep_ledger/schermate/schermata_allenamento.dart';
import 'package:rep_ledger/servizi/servizio_frasi.dart';
import 'package:rep_ledger/modelli/sessione.dart';

/// Schermata principale dell'app: mostra la frase motivazionale via HTTP,
/// i pulsanti di avvio rapido e lo storico degli allenamenti completati.
class SchermataHome extends StatefulWidget {
  const SchermataHome({super.key});

  @override
  State<SchermataHome> createState() => _SchermataHomeState();
}

class _SchermataHomeState extends State<SchermataHome> {
  final ServizioFrasi _servizioFrasi = ServizioFrasi();
  FraseMotivazionale? _frase;
  bool _caricamentoFrase = true;

  @override
  void initState() {
    super.initState();
    _caricaNuovaFrase();
  }

  /// Chiama ServizioFrasi per scaricare una frase (con fallback se offline).
  Future<void> _caricaNuovaFrase() async {
    setState(() => _caricamentoFrase = true);
    final lingua = context.read<ImpostazioniProvider>().locale.languageCode;
    final nuovaFrase = await _servizioFrasi.ottieniFraseDelGiorno(lingua);

    if (!mounted) return;
    setState(() {
      _frase = nuovaFrase;
      _caricamentoFrase = false;
    });
  }

  /// Apre la schermata di allenamento (da scheda se passata, altrimenti libera).
  void _avviaSessione([SchedaAllenamento? scheda]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SchermataAllenamento(scheda: scheda),
      ),
    );
  }

  /// Mostra un foglio dal basso (BottomSheet) per scegliere quale scheda avviare.
  void _mostraSceltaScheda(
    List<SchedaAllenamento> schede,
    AppLocalizations l10n,
  ) {
    if (schede.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.nessunaSchedaDisponibile)),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.scegliScheda,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              ...schede.map((scheda) {
                return ListTile(
                  leading: Icon(
                    Icons.play_circle_fill_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(scheda.nome),
                  subtitle: Text(
                    '${scheda.esercizi.length} ${l10n.navEsercizi.toLowerCase()}',
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop(); // Chiude il menu
                    _avviaSessione(scheda); // Avvia l'allenamento con quella scheda
                  },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  /// Formatta la data in modo semplice (es. 09/12/2026 • 16:30).
  String _formattaData(DateTime data) {
    final g = data.day.toString().padLeft(2, '0');
    final m = data.month.toString().padLeft(2, '0');
    final h = data.hour.toString().padLeft(2, '0');
    final min = data.minute.toString().padLeft(2, '0');
    return '$g/$m/${data.year} • $h:$min';
  }

  /// Apre una finestra con il riepilogo completo di esercizi, serie e pesi svolti.
void _mostraDettaglioSessione(
  SessioneAllenamento sessione,
  AllenamentoProvider provider,
  AppLocalizations l10n,
) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(sessione.titolo),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formattaData(sessione.data),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Divider(height: 20),
              ...sessione.esercizi.map((esSessione) {
                final esercizio =
                    provider.trovaEsercizioPerId(esSessione.esercizioId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        esercizio?.nome ?? (l10n.localeName.startsWith('it') // gestisco in caso rimuovo esercizio presente nello storico
                                            ? 'Esercizio rimosso'
                                            : 'Removed exercise'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      ...esSessione.serie.map((s) {
                        final stato = s.completata ? '✓' : '•';
                        return Text(
                          '$stato Serie ${s.numeroSerie}: ${s.valoreEseguito} '
                          '${s.pesoUsatoKg > 0 ? '× ${s.pesoUsatoKg} kg' : ''}',
                        );
                      }),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AllenamentoProvider>();
    final sessioni = provider.sessioni;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/ic_launcher.png',
              width: 50,
              height: 50,
              fit: BoxFit.cover,
            ),
            const SizedBox(width: 8),
            Text(
              l10n.appTitle,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // --- 1. RIQUADRO FRASE MOTIVAZIONALE (HTTP GET) ---
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.format_quote_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.fraseDelGiorno,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            onPressed:
                                _caricamentoFrase ? null : _caricaNuovaFrase,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_caricamentoFrase)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (_frase != null) ...[
                        Text(
                          '"${_frase!.testo}"',
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(fontStyle: FontStyle.italic),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '— ${_frase!.autore}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // --- 2. PULSANTI AVVIO ALLENAMENTO ---
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 10),
                child: Text(
                  l10n.avviaAllenamento,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          _mostraSceltaScheda(provider.schede, l10n),
                      icon: const Icon(Icons.list_alt_rounded),
                      label: Text(l10n.avviaDaScheda),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _avviaSessione(),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(l10n.sessioneLibera),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // --- 3. STORICO ULTIMI ALLENAMENTI ---
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 10),
                child: Text(
                  l10n.storicoAllenamenti,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              if (sessioni.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.nessunAllenamento,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                )
              else
                ...sessioni.map((sessione) {
                  // Calcola quante serie totali sono state spuntate come completate
                  final serieFatte = sessione.esercizi.fold<int>(
                    0,
                    (tot, es) =>
                        tot + es.serie.where((s) => s.completata).length,
                  );

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      onTap: () => _mostraDettaglioSessione(sessione, provider, l10n),
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.15),
                        child: Icon(
                          Icons.check_circle_outline_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        sessione.titolo,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${_formattaData(sessione.data)} • '
                        '${sessione.esercizi.length} ${l10n.navEsercizi.toLowerCase()} ($serieFatte ${l10n.labelSerie.toLowerCase()})',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => provider.eliminaSessione(sessione.id),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
