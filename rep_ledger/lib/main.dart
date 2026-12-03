// Avvia l’app Flutter e configura il tema e la schermata iniziale.
import 'package:flutter/material.dart';
import 'tema_app.dart';

void main() => runApp(const RepLedgerApp());

class RepLedgerApp extends StatelessWidget {
  const RepLedgerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'RepLedger',
        theme: TemaApp.chiaro,
        darkTheme: TemaApp.scuro,
        themeMode: ThemeMode.dark,
        home: const Scaffold(body: Center(child: Text('RepLedger'))),
      );
}
