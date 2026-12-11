import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:rep_ledger/l10n/app_localizations.dart';
import 'package:rep_ledger/providers/allenamento_provider.dart';
import 'package:rep_ledger/providers/impostazioni_provider.dart';
import 'package:rep_ledger/schermate/schermata_principale.dart';
import 'package:rep_ledger/tema_app.dart';

/// Funzione principale da cui parte l'applicazione.
/// È 'async' perché prima di disegnare lo schermo leggiamo i dati salvati.
void main() async {
  // Assicura che i canali nativi di Flutter siano pronti prima di usare SharedPreferences
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Prima inizializza Hive e apri tutti i Box
  await Hive.initFlutter();
  await Hive.openBox('esercizi');
  await Hive.openBox('schede');
  await Hive.openBox('sessioni');

  // 2. Carichiamo tema (scuro/chiaro) e lingua (IT/EN) salvati
  final impostazioniProvider = ImpostazioniProvider();
  await impostazioniProvider.caricaPreferenze();

  // 3. Carichiamo esercizi, schede e storico allenamenti dal dispositivo
  final allenamentoProvider = AllenamentoProvider();
  await allenamentoProvider.caricaTutto();

  // Avviamo l'app rendendo disponibili entrambi i Provider a tutte le schermate
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: impostazioniProvider),
        ChangeNotifierProvider.value(value: allenamentoProvider),
      ],
      child: const RepLedgerApp(),
    ),
  );
}

/// Widget radice dell'applicazione che configura aspetto, lingue e prima schermata.
class RepLedgerApp extends StatelessWidget {
  const RepLedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Ascolta i cambiamenti di tema o lingua: quando cambiano, ricostruisce MaterialApp
    final impostazioni = context.watch<ImpostazioniProvider>();

    return MaterialApp(
      title: 'RepLedger',
      debugShowCheckedModeBanner: false, // Nasconde il banner rosso "DEBUG" in alto a destra
      theme: TemaApp.temaChiaro, // Stile per la modalità chiara
      darkTheme: TemaApp.temaScuro, // Stile per la modalità scura
      themeMode: impostazioni.themeMode, // Tema attivo (scuro di default)
      locale: impostazioni.locale, // Lingua attiva (italiano di default)
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SchermataPrincipale(), // Prima schermata mostrata all'avvio
    );
  }
}