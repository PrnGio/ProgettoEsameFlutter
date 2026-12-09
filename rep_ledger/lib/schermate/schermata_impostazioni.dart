// Permette di cambiare tema e lingua dell’app.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rep_ledger/l10n/app_localizations.dart';
import 'package:rep_ledger/providers/impostazioni_provider.dart';

/// Schermata delle impostazioni: permette di cambiare tema (scuro/chiaro)
/// e lingua (Italiano/Inglese) salvando le scelte in locale.
class SchermataImpostazioni extends StatelessWidget {
  const SchermataImpostazioni({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 'watch' mette la schermata in ascolto: quando cambia tema o lingua, si aggiorna subito
    final impostazioni = context.watch<ImpostazioniProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navImpostazioni),
      ),
      body: Center(
        // Mantiene il contenuto centrato e leggibile anche su schermi Web larghi
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // --- SEZIONE 1: TEMA SCURO / CHIARO ---
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  l10n.impAspetto,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              Card(
                child: SwitchListTile(
                  secondary: Icon(
                    impostazioni.isTemaScuro
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(
                    l10n.impTemaScuro,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(l10n.impTemaScuroDesc),
                  value: impostazioni.isTemaScuro,
                  // 'read' chiama il metodo del Provider senza creare ascolti duplicati
                  onChanged: (nuovoValore) {
                    context.read<ImpostazioniProvider>().impostaTemaScuro(nuovoValore);
                  },
                ),
              ),

              const SizedBox(height: 24),

              // --- SEZIONE 2: LINGUA ITALIANO / INGLESE ---
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  l10n.impLingua,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.language_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.impLinguaDesc,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Pulsante a due segmenti per scegliere tra IT e EN
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<String>(
                          segments: [
                            ButtonSegment(
                              value: 'it',
                              label: Text(l10n.linguaItaliano),
                              icon: const Icon(Icons.translate_rounded),
                            ),
                            ButtonSegment(
                              value: 'en',
                              label: Text(l10n.linguaInglese),
                              icon: const Icon(Icons.translate_rounded),
                            ),
                          ],
                          selected: {impostazioni.locale.languageCode},
                          onSelectionChanged: (nuovaSelezione) {
                            context
                                .read<ImpostazioniProvider>()
                                .impostaLingua(nuovaSelezione.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}