# Panoramica Tecnica — RepLedger (`lib/`)

## 1. Mappa architetturale rapida

```text
lib/
├── main.dart
├── tema_app.dart
├── l10n/
│   ├── app_localizations.dart          (generato)
│   ├── app_localizations_en.dart       (generato)
│   ├── app_localizations_it.dart       (generato)
│   ├── app_en.arb
│   └── app_it.arb
├── modelli/
│   ├── esercizio.dart
│   ├── scheda.dart
│   └── sessione.dart
├── providers/
│   ├── allenamento_provider.dart
│   └── impostazioni_provider.dart
├── servizi/
│   ├── archivio_locale.dart
│   └── servizio_frasi.dart
└── schermate/
    ├── schermata_allenamento.dart
    ├── schermata_esercizi.dart
    ├── schermata_home.dart
    ├── schermata_impostazioni.dart
    ├── schermata_principale.dart
    └── schermata_schede.dart
```

- `main()` inizializza Flutter e Hive, apre i box e carica preferenze e dati prima di avviare l'interfaccia.
- `MultiProvider` espone i provider; le schermate leggono lo stato e le modifiche notificano i widget in ascolto.
- `AllenamentoProvider` gestisce in memoria esercizi, schede e storico; `ArchivioLocale` converte i modelli in mappe e li persiste in Hive.
- I modelli implementano conversione JSON; `ArchivioLocale` normalizza ricorsivamente le mappe lette da Hive.
- `ImpostazioniProvider` salva tema e lingua con SharedPreferences; la Home richiede le frasi a `ServizioFrasi` via HTTP con fallback locale.

## 2. Dettaglio file per file

### Root di `lib/`

### `lib/main.dart`
- **Ruolo:** inizializza persistenza e preferenze, poi avvia l'app con i provider globali.
- **Classi / Widget / Enum / Extension:** `RepLedgerApp` — `StatelessWidget` radice; `main()` — entry point asincrono.
- **Metodi principali:**
  - `main()` → inizializza binding e box Hive, carica preferenze e dati, quindi chiama `runApp`.
  - `RepLedgerApp.build(context)` → configura temi, locale, delegate e schermata iniziale.
- **Dipendenze e collegamenti:** Flutter Material, Hive CE Flutter, Provider, `AppLocalizations`, entrambi i provider, `SchermataPrincipale`, `TemaApp`.

### `lib/tema_app.dart`
- **Ruolo:** definisce i temi Material 3 chiaro e scuro e la palette primaria.
- **Classi / Widget / Enum / Extension:** `TemaApp` — classe di configurazione statica.
- **Metodi principali:**
  - `temaScuro` → getter `ThemeData` per il tema scuro.
  - `temaChiaro` → getter `ThemeData` per il tema chiaro.
- **Dipendenze e collegamenti:** Flutter Material; i due `ThemeData` sono selezionati da `RepLedgerApp` tramite `ImpostazioniProvider`.

### Modelli (`modelli/`)

### `lib/modelli/esercizio.dart`
- **Ruolo:** definisce categorie e misure degli esercizi, modello dati e catalogo iniziale.
- **Classi / Widget / Enum / Extension:** `CategoriaEsercizio` e `TipoMisura` — enum; `Esercizio` — classe dati; `StileCategoria` — extension su `CategoriaEsercizio`.
- **Metodi principali:**
  - `Esercizio.toJson()` / `Esercizio.fromJson(map)` → serializza e ricostruisce un esercizio; valori enum sconosciuti ricadono su petto e ripetizioni.
  - `StileCategoria.colore` → getter del colore associato alla categoria.
  - `StileCategoria.icona({size = 22})` → crea un `HugeIcon` per la categoria.
- **Dipendenze e collegamenti:** Flutter Material per `Color`/`Widget`, `hugeicons`; usato da provider, schermate e modelli scheda/sessione.

### `lib/modelli/scheda.dart`
- **Ruolo:** rappresenta una scheda e i parametri pianificati per ciascun esercizio.
- **Classi / Widget / Enum / Extension:** `EsercizioScheda` — classe dati con target, peso, pausa e note; `SchedaAllenamento` — classe dati con id, nome e lista di esercizi.
- **Metodi principali:**
  - `EsercizioScheda.toJson()` / `EsercizioScheda.fromJson(map)` → converte la riga della scheda; applica default ai campi opzionali mancanti.
  - `SchedaAllenamento.toJson()` / `SchedaAllenamento.fromJson(map)` → converte la scheda e ricostruisce la lista annidata.
- **Dipendenze e collegamenti:** nessun pacchetto esterno; `EsercizioScheda.esercizioId` collega il modello `Esercizio`; usato da provider e schermate schede/allenamento.

### `lib/modelli/sessione.dart`
- **Ruolo:** modella serie svolte, esercizi registrati e sessioni archiviate.
- **Classi / Widget / Enum / Extension:** `SerieRegistrata` — dati modificabili per la serie; `EsercizioSessione` — gruppo di serie per esercizio; `SessioneAllenamento` — dati di una sessione conclusa.
- **Metodi principali:**
  - `SerieRegistrata.toJson()` / `SerieRegistrata.fromJson(map)` → serializza la serie e ricostruisce i campi con default.
  - `EsercizioSessione.toJson()` / `EsercizioSessione.fromJson(map)` → converte esercizio svolto e serie.
  - `SessioneAllenamento.toJson()` / `SessioneAllenamento.fromJson(map)` → converte la sessione; la data usa ISO-8601 e `tryParse`, con fallback a `DateTime.now()`.
- **Dipendenze e collegamenti:** solo librerie Dart; usato da schermata allenamento, Home, provider e archivio.

### Provider (`providers/`)

### `lib/providers/allenamento_provider.dart`
- **Ruolo:** mantiene e aggiorna in memoria catalogo, schede e storico, persistendo le modifiche.
- **Classi / Widget / Enum / Extension:** `AllenamentoProvider` — `ChangeNotifier`.
- **Metodi principali:**
  - `caricaTutto()` → carica i tre insiemi dall'archivio e ordina gli esercizi.
  - `trovaEsercizioPerId(id)` → restituisce l'esercizio corrispondente o `null`.
  - `aggiungiEsercizio(...)` / `eliminaEsercizio(id)` → crea o rimuove un esercizio personalizzato; l'eliminazione lo toglie anche dalle schede.
  - `salvaScheda(scheda)` / `eliminaScheda(id)` → inserisce/aggiorna o rimuove una scheda.
  - `salvaSessione(sessione)` / `eliminaSessione(id)` → aggiorna lo storico, inserendo le nuove sessioni in testa.
  - `_ordinaEsercizi()` → ordina per indice categoria e poi per nome senza distinzione tra maiuscole/minuscole.
- **Dipendenze e collegamenti:** Flutter Material (`ChangeNotifier`), modelli `Esercizio`, `SchedaAllenamento`, `SessioneAllenamento`, servizio `ArchivioLocale`; letto dalle schermate tramite Provider.

### `lib/providers/impostazioni_provider.dart`
- **Ruolo:** gestisce tema e lingua correnti e ne persiste le preferenze.
- **Classi / Widget / Enum / Extension:** `ImpostazioniProvider` — `ChangeNotifier`.
- **Metodi principali:**
  - `caricaPreferenze()` → legge tema scuro e codice lingua da SharedPreferences (default: scuro e `it`).
  - `impostaTemaScuro(attivo)` → aggiorna e salva il tema.
  - `impostaLingua(codiceLingua)` → aggiorna e salva la lingua, se diversa da quella corrente.
- **Dipendenze e collegamenti:** Flutter Material, `shared_preferences`; consumato da `RepLedgerApp`, schermata impostazioni e Home.

### Servizi (`servizi/`)

### `lib/servizi/archivio_locale.dart`
- **Ruolo:** legge e salva esercizi, schede e sessioni nei box Hive.
- **Classi / Widget / Enum / Extension:** `ArchivioLocale` — servizio di persistenza.
- **Metodi principali:**
  - `_ottieniBox(nome)` → riusa il box Hive aperto o lo apre.
  - `_convertiMappa(raw)` → converte ricorsivamente le chiavi delle mappe in stringhe, incluse mappe annidate in liste.
  - `caricaEsercizi()` / `salvaEsercizi(lista)` → legge gli esercizi, usa il catalogo iniziale se il box è vuoto, oppure riscrive il box.
  - `caricaSchede()` / `salvaSchede(lista)` → legge e riscrive le schede.
  - `caricaSessioni()` / `salvaSessioni(lista)` → legge e riscrive lo storico.
- **Dipendenze e collegamenti:** `hive_ce`; serializzazione dei tre modelli; i nomi box sono `esercizi`, `schede`, `sessioni`.

### `lib/servizi/servizio_frasi.dart`
- **Ruolo:** richiede una frase casuale all'endpoint remoto e fornisce un testo di fallback se la richiesta fallisce.
- **Classi / Widget / Enum / Extension:** `FraseMotivazionale` — classe dati con testo, autore e flag `isOffline`; `ServizioFrasi` — servizio HTTP.
- **Metodi principali:**
  - `ottieniFraseDelGiorno(codiceLingua)` → effettua GET con timeout di 5 secondi, legge `quote` e `author` su status 200, altrimenti restituisce il fallback IT o EN.
- **Dipendenze e collegamenti:** `dart:convert`, pacchetto `http`; chiamato dalla Home. `codiceLingua` determina solo il fallback, non viene inviato all'endpoint.

### Schermate (`schermate/`)

### `lib/schermate/schermata_principale.dart`
- **Ruolo:** contiene la navigazione a quattro sezioni e adatta rail/barra alla larghezza disponibile.
- **Classi / Widget / Enum / Extension:** `SchermataPrincipale` — `StatefulWidget`; `_SchermataPrincipaleState` — stato con indice selezionato.
- **Metodi principali:**
  - `build(context)` → mostra `NavigationRail` da 600 px in su, altrimenti `NavigationBar`; cambia sezione con `setState`.
- **Dipendenze e collegamenti:** Flutter Material, `AppLocalizations` e schermate Home, esercizi, schede e impostazioni.

### `lib/schermate/schermata_home.dart`
- **Ruolo:** mostra frase motivazionale, avvio allenamento e storico con dettaglio delle sessioni.
- **Classi / Widget / Enum / Extension:** `SchermataHome` — `StatefulWidget`; `_SchermataHomeState` — stato della frase e caricamento.
- **Metodi principali:**
  - `_caricaNuovaFrase()` → legge la lingua dal provider, richiede la frase e aggiorna lo stato locale.
  - `_avviaSessione([scheda])` → apre `SchermataAllenamento`, libera o precompilata.
  - `_mostraSceltaScheda(schede, l10n)` → mostra la selezione delle schede o uno `SnackBar` se non ce ne sono.
  - `_formattaData(data)` → formatta data e ora in stringa.
  - `_mostraDettaglioSessione(sessione, provider, l10n)` → mostra data, esercizi e serie in un dialog.
  riscontrato e risolto problema in caso un nuovo esercizio appartenente ad una sessione venisse eliminato ora compare una frase senza un numero id random.
  - `build(context)` → renderizza frase, azioni e storico; calcola il numero di serie completate.
- **Dipendenze e collegamenti:** Provider allenamento e impostazioni, `ServizioFrasi`, modelli scheda/sessione, `SchermataAllenamento`, `AppLocalizations`; `Image.asset` usa `assets/ic_launcher.png`.

### `lib/schermate/schermata_esercizi.dart`
- **Ruolo:** filtra il catalogo per categoria e permette di creare o eliminare esercizi personalizzati.
- **Classi / Widget / Enum / Extension:** `SchermataEsercizi` — `StatefulWidget`; `_SchermataEserciziState` — filtro locale; `_DialogNuovoEsercizio` — `StatefulWidget` privato; `_DialogNuovoEsercizioState` — stato e form del dialog.
- **Metodi principali:**
  - `_etichettaCategoria(cat, l10n)` → traduce una categoria (presente nello stato schermata e nello stato dialog).
  - `_apriDialogNuovoEsercizio()` → apre il form con la categoria filtrata iniziale o petto.
  - `_salva()` → valida il nome, invoca `aggiungiEsercizio` e chiude il dialog.
  - `build(context)` → mostra filtro, catalogo e azione di eliminazione solo per elementi non predefiniti.
  - `initState()` / `dispose()` del dialog → inizializza la categoria e rilascia il controller del nome.
- **Dipendenze e collegamenti:** Provider `AllenamentoProvider`, modello `Esercizio` e relativi enum/extension, `AppLocalizations`.

### `lib/schermate/schermata_schede.dart`
- **Ruolo:** elenca, crea, modifica ed elimina schede con i relativi target di allenamento.
- **Classi / Widget / Enum / Extension:** `SchermataSchede` — `StatelessWidget`; `_PaginaEditorScheda` — `StatefulWidget` privato; `_PaginaEditorSchedaState` — stato editor; `_DialogEsercizioScheda` — `StatefulWidget` privato; `_DialogEsercizioSchedaState` — stato del dialog.
- **Metodi principali:**
  - `_apriEditorScheda(context, [scheda])` → apre l'editor per creazione o modifica.
  - `_configuraEsercizio({indiceModifica})` → apre il dialog e aggiunge o sostituisce una riga locale.
  - `_salvaScheda()` → valida nome e lista, crea/aggiorna la scheda tramite provider.
  - `_cambiaFiltro(nuovaCat, tuttiGliEsercizi)` → aggiorna categoria e, se serve, seleziona un esercizio visibile.
  - `_conferma()` → crea `EsercizioScheda` dai campi del form e lo restituisce al chiamante.
  - `_etichettaCategoria(cat, l10n)` → associa categoria ed etichetta localizzata.
  - `build(context)` nei widget → mostra elenco/editor/dialog e i rispettivi form.
- **Dipendenze e collegamenti:** Provider `AllenamentoProvider`, modelli `Esercizio`, `EsercizioScheda`, `SchedaAllenamento`, enum categoria/misura e `AppLocalizations`.

### `lib/schermate/schermata_allenamento.dart`
- **Ruolo:** registra esercizi e serie in una sessione libera o avviata da una scheda e salva la sessione nello storico.
- **Classi / Widget / Enum / Extension:** `SchermataAllenamento` — `StatefulWidget` con `SchedaAllenamento?`; `_SchermataAllenamentoState` — stato locale della sessione; `_DialogScegliEsercizio` — `StatefulWidget` privato; `_DialogScegliEsercizioState` — filtro del dialog.
- **Metodi principali:**
  - `initState()` → inizializza esercizi e serie dalla scheda, se passata.
  - `_aggiungiEsercizioAlVolo()` → apre il selettore e aggiunge una serie iniziale (60 sec o 10 ripetizioni).
  - `_aggiungiSerie(esercizioSessione, isTempo)` → aggiunge una serie copiando i valori dell'ultima, se esiste.
  - `_terminaESalva(l10n)` → crea e salva `SessioneAllenamento`, mostra conferma e torna indietro.
  - `_etichettaCategoria(cat, l10n)` → localizza la categoria nel dialog di selezione.
  - `build(context)` → consente modifica del peso/valore, spunta completamento, rimozione esercizi e salvataggio.
- **Dipendenze e collegamenti:** Provider `AllenamentoProvider`, modelli esercizio/scheda/sessione, `AppLocalizations`; apre `_DialogScegliEsercizio`.

### `lib/schermate/schermata_impostazioni.dart`
- **Ruolo:** espone i controlli per tema scuro e lingua italiana/inglese.
- **Classi / Widget / Enum / Extension:** `SchermataImpostazioni` — `StatelessWidget`.
- **Metodi principali:**
  - `build(context)` → osserva `ImpostazioniProvider` e inoltra le scelte di tema e lingua ai relativi setter.
- **Dipendenze e collegamenti:** Provider `ImpostazioniProvider`, `AppLocalizations`, Flutter Material.

### Localizzazione (`l10n/`)

`app_it.arb` e `app_en.arb` definiscono **54 chiavi di traduzione ciascuno** per italiano e inglese; `app_localizations.dart`, `app_localizations_en.dart` e `app_localizations_it.dart` sono i sorgenti generati letti per verifica e non sono dettagliati qui.

## 3. Tabella di riepilogo (per ripasso veloce)

| File | Responsabilità | Tipo di stato (Nessuno / Locale setState / Globale Provider) |
|---|---|---|
| `main.dart` | Avvio e configurazione app/provider | Globale Provider |
| `tema_app.dart` | Definizione temi | Nessuno |
| `modelli/esercizio.dart` | Catalogo e dati esercizio | Nessuno |
| `modelli/scheda.dart` | Dati scheda e target | Nessuno |
| `modelli/sessione.dart` | Dati sessione e serie | Nessuno |
| `providers/allenamento_provider.dart` | Catalogo, schede, storico | Globale Provider |
| `providers/impostazioni_provider.dart` | Tema e lingua | Globale Provider |
| `servizi/archivio_locale.dart` | Persistenza Hive | Nessuno |
| `servizi/servizio_frasi.dart` | Frasi HTTP e fallback | Nessuno |
| `schermate/schermata_principale.dart` | Navigazione responsive | Locale setState |
| `schermate/schermata_home.dart` | Frase, avvio e storico | Locale setState + Globale Provider |
| `schermate/schermata_esercizi.dart` | Filtro e catalogo esercizi | Locale setState + Globale Provider |
| `schermate/schermata_schede.dart` | Elenco e editor schede | Globale Provider + Locale setState (editor) |
| `schermate/schermata_allenamento.dart` | Registrazione sessione | Locale setState + Globale Provider |
| `schermate/schermata_impostazioni.dart` | Controlli preferenze | Globale Provider |
| `l10n/app_localizations*.dart` (generati) | Delegate e stringhe localizzate | Nessuno |

## 4. Punti tecnici degni di nota (utile per l'orale)

1. Avvio sequenziale: Hive, preferenze e dati vengono caricati prima di `runApp` (`lib/main.dart`).
2. `_convertiMappa` normalizza ricorsivamente mappe Hive anche dentro liste annidate, necessarie per schede e serie (`lib/servizi/archivio_locale.dart`).
3. Eliminare un esercizio personalizzato lo rimuove anche dalle schede; i riferimenti nello storico sessioni non vengono rimossi dal provider (`lib/providers/allenamento_provider.dart`).
4. `StileCategoria` associa a ogni enum colore e icona, centralizzando lo stile delle categorie (`lib/modelli/esercizio.dart`).
5. La navigazione passa da `NavigationBar` a `NavigationRail` a 600 px; il dialog scheda usa `MediaQuery.sizeOf` alla stessa soglia (`lib/schermate/schermata_principale.dart`, `lib/schermate/schermata_schede.dart`).
6. Le frasi hanno timeout di 5 secondi e fallback IT/EN; la UI non legge `FraseMotivazionale.isOffline` e la lingua non viene inviata all'API (`lib/servizi/servizio_frasi.dart`, `lib/schermate/schermata_home.dart`).
