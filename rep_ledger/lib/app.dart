// È il contenitore generale dell'applicazione.

// Qui configureremo:
// - Provider globali;
// - MaterialApp;
// - tema chiaro e scuro;
// - lingua;
// - navigazione iniziale.

MaterialApp(
  title: 'RepLedger',
  theme: TemaApp.chiaro,
  darkTheme: TemaApp.scuro,
  themeMode: impostazioni.tema,
  home: const SchermataPrincipale(),
);