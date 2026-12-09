// Fornisce il guscio responsive con NavigationBar o NavigationRail.

import 'package:flutter/material.dart';
import 'package:rep_ledger/l10n/app_localizations.dart';
import 'package:rep_ledger/schermate/schermata_esercizi.dart';
import 'package:rep_ledger/schermate/schermata_impostazioni.dart';
import 'package:rep_ledger/schermate/schermata_schede.dart';

/// Contenitore principale dell'app che gestisce la navigazione tra le 4 sezioni
/// e adatta il layout in base alla larghezza dello schermo (Responsive Design).
class SchermataPrincipale extends StatefulWidget {
  const SchermataPrincipale({super.key});

  @override
  State<SchermataPrincipale> createState() => _SchermataPrincipaleState();
}

class _SchermataPrincipaleState extends State<SchermataPrincipale> {
  // Memorizza quale scheda della barra è attualmente selezionata (0 = Home)
  int _indiceSelezionato = 0;

  @override
  Widget build(BuildContext context) {
    // Recupera il dizionario delle traduzioni nella lingua corrente
    final l10n = AppLocalizations.of(context)!;

    // Elenco delle 4 schermate corrispondenti alle 4 voci del menu
    final schermate = <Widget>[
      _SegnapostoSchermata(titolo: l10n.navHome, icona: Icons.home_rounded),
      const SchermataEsercizi(),
      const SchermataSchede(),
      const SchermataImpostazioni(),
    ];

    // LayoutBuilder misura lo spazio disponibile sullo schermo in tempo reale
    return LayoutBuilder(
      builder: (context, constraints) {
        // Soglia standard: >= 600px significa Web desktop, tablet o telefono in orizzontale
        final isSchermoGrande = constraints.maxWidth >= 600;

        if (isSchermoGrande) {
          // --- LAYOUT SCHERMI GRANDI (Web / Tablet): Menu laterale a sinistra ---
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _indiceSelezionato,
                  onDestinationSelected: (index) {
                    setState(() => _indiceSelezionato = index); // Cambia pagina
                  },
                  labelType: NavigationRailLabelType.all, // Mostra sempre le etichette sotto le icone
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Icon(
                      Icons.bolt_rounded,
                      size: 32,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home_rounded),
                      label: Text(l10n.navHome),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.fitness_center_outlined),
                      selectedIcon: const Icon(Icons.fitness_center_rounded),
                      label: Text(l10n.navEsercizi),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.list_alt_outlined),
                      selectedIcon: const Icon(Icons.list_alt_rounded),
                      label: Text(l10n.navSchede),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.settings_outlined),
                      selectedIcon: const Icon(Icons.settings_rounded),
                      label: Text(l10n.navImpostazioni),
                    ),
                  ],
                ),
                const VerticalDivider(thickness: 1, width: 1), // Linea verticale separatrice
                // Expanded fa occupare alla schermata attiva tutto lo spazio rimanente a destra
                Expanded(child: schermate[_indiceSelezionato]),
              ],
            ),
          );
        }

        // --- LAYOUT SMARTPHONE (< 600px): Barra di navigazione in basso ---
        return Scaffold(
          body: schermate[_indiceSelezionato],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _indiceSelezionato,
            onDestinationSelected: (index) {
              setState(() => _indiceSelezionato = index);
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.fitness_center_outlined),
                selectedIcon: const Icon(Icons.fitness_center_rounded),
                label: l10n.navEsercizi,
              ),
              NavigationDestination(
                icon: const Icon(Icons.list_alt_outlined),
                selectedIcon: const Icon(Icons.list_alt_rounded),
                label: l10n.navSchede,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings_rounded),
                label: l10n.navImpostazioni,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Widget privato (inizia con '_') usato temporaneamente finché non creiamo le schermate vere.
class _SegnapostoSchermata extends StatelessWidget {
  final String titolo;
  final IconData icona;

  const _SegnapostoSchermata({required this.titolo, required this.icona});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titolo)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icona, size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(titolo, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}