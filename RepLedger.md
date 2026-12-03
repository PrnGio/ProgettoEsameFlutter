# RepLedger

**Obiettivo principale:** sviluppare un'app Android completamente funzionante offline per gestire le schede e gli allenamenti in palestra. Per rispettare gli obiettivi dell'esame, l'app sarà sviluppata anche in formato WebApp, con collegamento online tramite chiamate GET e SET.

---

## Funzionamento dell'app (demo semplificata per l'esame)

### 1. Home
All'avvio l'app mostra la schermata Home, dove è possibile:
- avviare un allenamento da una scheda esistente;
- avviare una sessione libera, aggiungendo man mano i log dei vari esercizi svolti;
- leggere la frase motivazionale del giorno (vedi punto 5).

### 2. Schermata Esercizi
- Lista completa di tutti gli esercizi, divisi per categorie: **petto, schiena, gambe, spalle, braccia, addome**.
- Gli esercizi più conosciuti sono già presenti.
- È possibile inserire un nuovo esercizio, scegliendo:
  - nome;
  - categoria di appartenenza;
  - tipo: **a tempo** oppure **a ripetizioni**.

### 3. Schermata Schede
- All'inizio è vuota.
- È possibile creare una scheda inserendo il nome e i vari esercizi.

**Esempio, esercizio a ripetizioni:**

| Campo | Valore |
| :--- | :--- |
| Esercizio | Panca piana con bilanciere |
| Serie | 3 |
| Ripetizioni | 8 |
| Peso | 60 kg |
| Pausa | 120 sec |
| Note | Tieni lo stesso peso finché non fai 3x8, poi aumenta |

**Esempio, esercizio a tempo** (al posto delle ripetizioni si indicano i secondi):

| Campo | Valore |
| :--- | :--- |
| Esercizio | Plank |
| Serie | 2 |
| Durata | 60 sec |
| Pausa | 90 sec |
| Note | ... |

### 4. Schermata Impostazioni
- **Lingua:** scelta tra italiano e inglese.
- **Tema:** modalità scura o chiara.
  - Di default l'app parte in modalità **scura**, indipendentemente dall'impostazione del telefono (c'è anche l'opzione automatica, ma chi ha il telefono in modalità notte e preferisce l'app chiara, o viceversa, può scegliere manualmente).

### 5. Servizio remoto (HTTP)
- Una semplice chiamata HTTP per richiedere la **frase motivazionale del giorno**, che viene mostrata nella Home.

---

# Progetto PDMIU

## Specifiche del progetto

Crea un'applicazione sviluppata in **Flutter** per almeno una piattaforma tra quelle supportate dal framework (Android, iOS, Web, Windows, macOS), seguendo le best practice e le linee guida specifiche della piattaforma.

Non ci sono requisiti specifici in termini di funzionalità e ambito dell'applicazione: si può sviluppare qualsiasi tipo di applicazione mobile ritenuta interessante o utile per dimostrare di aver acquisito le competenze di sviluppo Flutter richieste. In caso di dubbi sull'accettabilità di un'idea, è possibile inviare al docente una breve descrizione del progetto.

- **Progetto individuale:** il progetto è inteso come lavoro individuale.
- **Progetto di gruppo:** per progetti particolarmente complessi è possibile proporre un lavoro di gruppo (massimo 3 persone). Prima di iniziare, inviare una proposta e una descrizione di come si intende suddividere le responsabilità tra i partecipanti.

---

## Consegna del progetto

Il progetto deve essere consegnato **almeno 48 ore prima dell'esame**. *Esempio: se l'esame è alle 14:00 del 16 gennaio, consegnare entro le 14:00 del 15 gennaio.*

Consegna tramite e-mail con le seguenti informazioni:

1. la sessione d'esame a cui si parteciperà (data);
2. nome completo e numero di matricola;
3. una brevissima descrizione del progetto (massimo 1 o 2 righe);
4. l'URL del repository GitHub pubblico che contiene il progetto.

> **Nota:** chi preferisce non usare GitHub può consegnare il progetto come archivio ZIP tramite e-mail.

### Requisiti del repository e `README.md`

Il repository GitHub deve contenere l'intero progetto e tutti i file accessori necessari per compilare ed eseguire l'applicazione. Nella directory principale va aggiunto un file `README.md` con una breve descrizione del progetto, che contenga in particolare:

- **A. Dati autore:** nome e numero di matricola.
- **B. Titolo:** titolo del progetto.
- **C. Panoramica:** breve panoramica dell'idea del progetto e delle funzionalità principali dell'applicazione.
- **D. Esperienza utente (UX):** descrizione di come vengono eseguite le azioni utente più comuni tramite l'interfaccia (UI). Aggiungere almeno un paio di screenshot.
- **E. Tecnologia:**
  - se sono stati utilizzati pacchetti Dart/Flutter specifici, descrivere quali e perché;
  - se sono state fatte scelte implementative degne di nota, descriverle;
  - se l'applicazione memorizza dati o comunica con un server remoto, descrivere perché e come;
  - se sono stati riscontrati e risolti problemi durante l'implementazione, descrivere cos'è successo.

Il `README.md` non deve essere molto lungo, ma deve evidenziare sinteticamente i punti principali dell'app e le scelte implementative effettuate.

---

## Esame orale

L'esame orale consiste in una presentazione/demo del progetto:

- panoramica dell'applicazione e delle sue funzionalità principali;
- dimostrazione dei casi d'uso più comuni e descrizione delle scelte implementative;
- analisi di parti specifiche del codice, con discussione delle scelte fatte e delle possibili aree di miglioramento.

---

## Criteri di valutazione

Il voto è la somma dei seguenti criteri:

| Criterio | Contributo al voto |
| :--- | :---: |
| Applicazione mobile Flutter funzionante e priva di crash per una piattaforma. Punti bonus in base al numero di funzionalità. | **18–20** |
| Navigazione tra più schermate/pagine con elementi UI specifici della piattaforma (drawer, bottom bar, ecc.). Punti bonus in base alla complessità. | **+1–2** |
| Persistenza dei dati sul dispositivo (impostazioni, file, database, ecc.). | **+2** |
| Comunicazione con un servizio remoto (HTTP o altro). | **+2** |
| Design dell'interfaccia responsive, che supporti almeno due modalità (orizzontale/verticale, piccolo/grande, ecc.). | **+2** |
| Utilizzo di un pacchetto per lo state management. | **+1** |
| Attenzione ai dettagli nella UX, elementi UI personalizzati, cura per la tipografia, schema di colori personalizzato, ecc. | **+1** |
| Multipiattaforma (l'app funziona su una o più altre piattaforme). | **+1** |
