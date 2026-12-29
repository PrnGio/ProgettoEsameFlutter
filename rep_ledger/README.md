# RepLedger

**Studente:** [Giorgio Pranzetti]  
**Matricola:** [351227]  
**Appello:** [11/01/2027]

---

## Panoramica del progetto

**RepLedger** è un'app multipiattaforma (Android e Web) sviluppata in Flutter per pianificare schede e registrare allenamenti in palestra. È pensata con un approccio *offline-first*, così da poter consultare il catalogo, creare schede e salvare carichi e ripetizioni anche senza connessione.

### Funzionalità principali
* **Catalogo esercizi:** suddiviso in 6 gruppi muscolari (*Petto, Schiena, Gambe, Spalle, Braccia, Addome*), identificati da colore e icona dedicata, con supporto a esercizi a ripetizioni e a tempo. Permette di creare nuovi esercizi ed eliminare quelli personalizzati (proteggendo quelli predefiniti).
* **Gestione schede:** creazione, modifica ed eliminazione di schede complete di serie, ripetizioni/secondi, peso consigliato (kg), tempo di recupero e note per esercizio.
* **Allenamento e storico:** avvio di sessioni libere o da scheda, aggiunta di esercizi e serie al volo, modifica dei valori eseguiti in tempo reale e archiviazione cronologica nello storico con vista di dettaglio.
* **Frase motivazionale di rete:** recupero asincrono via HTTP di una frase casuale con fallback automatico offline localizzato.
* **Personalizzazione:** interfaccia bilingue **Italiano / Inglese** (54 chiavi per lingua) e tema **Material 3** scuro/chiaro persistente.

---

## Esperienza utente (UX) e Screenshot

L'app è strutturata su 4 sezioni principali collegate tramite **`NavigationBar`** su schermi compatti (`< 600 px`) e **`NavigationRail`** su schermi ampi (`≥ 600 px`):

1. **Home:** mostra la frase motivazionale (con tasto di aggiornamento), le azioni rapide per avviare un allenamento libero o da scheda e l'elenco delle sessioni passate; toccando una voce dello storico si apre il dettaglio completo di esercizi e serie.
2. **Esercizi:** consente di filtrare il catalogo per categoria tramite chip e aggiungere nuovi esercizi dal pulsante flottante; gli esercizi creati dall'utente includono l'icona di eliminazione.
3. **Schede:** raccoglie le schede create e apre un editor dedicato per nome ed esercizi; il dialogo di inserimento/modifica filtra gli esercizi per categoria e imposta serie, target (rep/sec), peso, pausa e note.
4. **Impostazioni:** permette di cambiare tema (scuro/chiaro) e lingua (IT/EN) con effetto immediato e salvataggio automatico.

**Flusso d'uso tipico:** *Esercizi* (eventuale creazione esercizio) → *Schede* (creazione e salvataggio target) → *Home* (avvio da scheda) → modifica/spunta delle serie → *Termina e salva* → consultazione nello storico.

### Screenshot

<!-- Carica le immagini in docs/screenshots/ e aggiorna i nomi dei file se necessario -->

| Home (Mobile) | Schede / Editor (Mobile) | Allenamento (Mobile) |
| :---: | :---: | :---: |
| ![Home Mobile](docs/screenshots/home_mobile.jpeg) | ![Schede Mobile](docs/screenshots/schede_mobile.jpeg) | ![Allenamento Mobile](docs/screenshots/allenamento_mobile.jpeg) |

| Vista Desktop / Web (Layout responsive) | Modalità offline / Tema chiaro |
| :---: | :---: |
| ![Web Desktop](docs/screenshots/web_desktop.png) | ![Offline o Tema Chiaro](docs/screenshots/tema_chiaro_offline.jpeg) |

---

## Architettura e Tecnologie

```text
lib/
├── main.dart                     # Inizializzazione Hive CE, preferenze e MultiProvider
├── tema_app.dart                 # Temi Material 3 (scuro e chiaro)
├── l10n/                         # Traduzioni IT/EN (app_it.arb, app_en.arb + generati)
├── modelli/                      # Classi dati con serializzazione JSON
│   ├── esercizio.dart
│   ├── scheda.dart
│   └── sessione.dart
├── providers/                    # State management globale (ChangeNotifier)
│   ├── allenamento_provider.dart
│   └── impostazioni_provider.dart
├── servizi/                      # Persistenza locale e chiamate di rete
│   ├── archivio_locale.dart
│   └── servizio_frasi.dart
└── schermate/                    # Pagine UI e dialoghi
    ├── schermata_principale.dart
    ├── schermata_home.dart
    ├── schermata_esercizi.dart
    ├── schermata_schede.dart
    ├── schermata_allenamento.dart
    └── schermata_impostazioni.dart
```

### Pacchetti utilizzati
* **`provider`:** gestione dello stato globale tramite `MultiProvider` (`AllenamentoProvider` per catalogo, schede e storico; `ImpostazioniProvider` per tema e lingua). Lo stato locale temporaneo (filtri, campi dei dialog e sessione in corso) resta negli `StatefulWidget` con `setState`.
* **`hive_ce` e `hive_ce_flutter`:** database NoSQL chiave-valore scritto in Dart puro per salvare esercizi, schede e sessioni nei tre box `esercizi`, `schede` e `sessioni`. Utilizza file binari su Android e **IndexedDB** su Web con un unico codice sorgente, senza dipendenze `dart:io`.
* **`shared_preferences`:** dedicato solo alle impostazioni leggere (tema scuro e codice lingua, con valori predefiniti scuro e `it`).
* **`http`:** chiamate `GET` asincrone in `ServizioFrasi` verso `[nome / URL endpoint API]` per ottenere una frase casuale in JSON (`quote`, `author`).
* **`hugeicons`:** icone vettoriali offline associate alle categorie muscolari insieme a colori dedicati tramite l'`extension StileCategoria` su `CategoriaEsercizio`.
* **`flutter_localizations` (SDK Flutter):** gestione delle traduzioni IT/EN a partire dai file `.arb`.

### Scelte implementative principali
* **Separazione dei livelli e persistenza:** tutta la logica di storage strutturato è isolata in `ArchivioLocale`, rendendo modelli, provider e UI indipendenti dal motore scelto. `SharedPreferences` resta confinato alle preferenze semplici, mentre Hive CE gestisce liste strutturate e storiche in crescita.
* **Serializzazione JSON manuale senza code generation:** i modelli implementano `toJson()`/`fromJson()` (date in ISO-8601 con `tryParse` e valori di fallback sicuri). Un metodo ricorsivo `_convertiMappa` in `ArchivioLocale` converte le mappe `Map<dynamic, dynamic>` restituite da Hive in `Map<String, dynamic>`, comprese le strutture annidate di schede e serie.
* **Resilienza di rete:** `ServizioFrasi.ottieniFraseDelGiorno()` applica un timeout di **5 secondi**; in caso di errore HTTP o assenza di connessione restituisce una frase di fallback localizzata (IT/EN) che avvisa esplicitamente l'utente dello stato offline, mantenendo nel modello il flag `isOffline` per eventuali usi futuri nella UI. La lingua corrente seleziona solo il fallback (non viene inviata all'endpoint remoto).
* **Layout responsive:** soglia unica a **`600 px`** tramite `MediaQuery.sizeOf` per passare da `NavigationBar` a `NavigationRail` nella navigazione principale e da scorrimento orizzontale a `Wrap` per i filtri categoria nell'editor delle schede; le viste centrali limitano la larghezza massima con `ConstrainedBox(maxWidth: 800)`.

### Problemi incontrati e risolti
1. **`HiveError: Box not found` su Flutter Web:** durante il caricamento iniziale, `AllenamentoProvider` tentava di accedere ai box prima che `Hive.openBox()` fosse concluso, causando schermata bianca. Risolto rendendo sequenziale l'inizializzazione con `await` in `main()` prima di `runApp()` e aggiungendo il metodo difensivo `_ottieniBox()` in `ArchivioLocale` (`isBoxOpen` / `openBox`).
2. **Riferimenti orfani e crash aprendo le schede:** non essendoci vincoli `ON DELETE CASCADE` in un database NoSQL, l'eliminazione di un esercizio personalizzato lasciava il suo ID nelle schede salvate, mostrando il codice grezzo e mandando in crash il `DropdownButtonFormField` alla modifica. Risolto con rimozione a cascata in `AllenamentoProvider.eliminaEsercizio()`, ricerca sicura tramite `trovaEsercizioPerId()` e validazione dell'ID iniziale nel dialogo dell'editor schede.
3. **Conversione delle mappe annidate in Hive:** le mappe lette dai box venivano restituite come `Map<dynamic, dynamic>`, generando errori di cast nei `fromJson` con liste annidate (esercizi in scheda e serie in sessione). Risolto con `_convertiMappa`, che normalizza ricorsivamente chiavi e liste.

---

## Avvio e build

```bash
flutter pub get

# Web (Chrome)
flutter run -d chrome

# Android (dispositivo o emulatore collegato)
flutter run

# Build APK di rilascio
flutter build apk --release
```

*(I file generati di localizzazione sono inclusi in `lib/l10n/`; dopo modifiche ai file `.arb`, rigenerarli con `flutter gen-l10n`.)*

---

## Sviluppi futuri
Considerato il mio interesse per questo progetto sto già implementando una seconda versione molto migliorata con varie aggiunte utilizzando Agenti IA e vibe coding per pubblicarla su play store così da poterla usare.
Ovviamente non allego quel progetto considerato l'estremo utilizzo dell' IA.
P.s. in caso fosse conclusa la prima versione includo link per scaricarla: "LINK"