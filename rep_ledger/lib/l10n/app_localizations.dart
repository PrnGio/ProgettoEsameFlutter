import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In it, this message translates to:
  /// **'RepLedger'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In it, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navEsercizi.
  ///
  /// In it, this message translates to:
  /// **'Esercizi'**
  String get navEsercizi;

  /// No description provided for @navSchede.
  ///
  /// In it, this message translates to:
  /// **'Schede'**
  String get navSchede;

  /// No description provided for @navImpostazioni.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get navImpostazioni;

  /// No description provided for @catTutte.
  ///
  /// In it, this message translates to:
  /// **'Tutte'**
  String get catTutte;

  /// No description provided for @catPetto.
  ///
  /// In it, this message translates to:
  /// **'Petto'**
  String get catPetto;

  /// No description provided for @catSchiena.
  ///
  /// In it, this message translates to:
  /// **'Schiena'**
  String get catSchiena;

  /// No description provided for @catGambe.
  ///
  /// In it, this message translates to:
  /// **'Gambe'**
  String get catGambe;

  /// No description provided for @catSpalle.
  ///
  /// In it, this message translates to:
  /// **'Spalle'**
  String get catSpalle;

  /// No description provided for @catBraccia.
  ///
  /// In it, this message translates to:
  /// **'Braccia'**
  String get catBraccia;

  /// No description provided for @catAddome.
  ///
  /// In it, this message translates to:
  /// **'Addome'**
  String get catAddome;

  /// No description provided for @tipoRipetizioni.
  ///
  /// In it, this message translates to:
  /// **'A ripetizioni'**
  String get tipoRipetizioni;

  /// No description provided for @tipoTempo.
  ///
  /// In it, this message translates to:
  /// **'A tempo (sec)'**
  String get tipoTempo;

  /// No description provided for @nuovoEsercizio.
  ///
  /// In it, this message translates to:
  /// **'Nuovo esercizio'**
  String get nuovoEsercizio;

  /// No description provided for @nomeEsercizioHint.
  ///
  /// In it, this message translates to:
  /// **'Nome esercizio (es. Dip alle parallele)'**
  String get nomeEsercizioHint;

  /// No description provided for @selezionaCategoria.
  ///
  /// In it, this message translates to:
  /// **'Categoria muscolare'**
  String get selezionaCategoria;

  /// No description provided for @selezionaTipo.
  ///
  /// In it, this message translates to:
  /// **'Modalità di esecuzione'**
  String get selezionaTipo;

  /// No description provided for @annulla.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get annulla;

  /// No description provided for @salva.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get salva;

  /// No description provided for @nessunEsercizio.
  ///
  /// In it, this message translates to:
  /// **'Nessun esercizio in questa categoria'**
  String get nessunEsercizio;

  /// No description provided for @impAspetto.
  ///
  /// In it, this message translates to:
  /// **'Aspetto'**
  String get impAspetto;

  /// No description provided for @impTemaScuro.
  ///
  /// In it, this message translates to:
  /// **'Modalità scura'**
  String get impTemaScuro;

  /// No description provided for @impTemaScuroDesc.
  ///
  /// In it, this message translates to:
  /// **'Attiva il tema scuro per ridurre l\'affaticamento visivo'**
  String get impTemaScuroDesc;

  /// No description provided for @impLingua.
  ///
  /// In it, this message translates to:
  /// **'Lingua applicazione'**
  String get impLingua;

  /// No description provided for @impLinguaDesc.
  ///
  /// In it, this message translates to:
  /// **'Scegli la lingua dell\'interfaccia'**
  String get impLinguaDesc;

  /// No description provided for @linguaItaliano.
  ///
  /// In it, this message translates to:
  /// **'Italiano'**
  String get linguaItaliano;

  /// No description provided for @linguaInglese.
  ///
  /// In it, this message translates to:
  /// **'English'**
  String get linguaInglese;

  /// No description provided for @nuovaScheda.
  ///
  /// In it, this message translates to:
  /// **'Nuova scheda'**
  String get nuovaScheda;

  /// No description provided for @modificaScheda.
  ///
  /// In it, this message translates to:
  /// **'Modifica scheda'**
  String get modificaScheda;

  /// No description provided for @nessunaScheda.
  ///
  /// In it, this message translates to:
  /// **'Nessuna scheda salvata'**
  String get nessunaScheda;

  /// No description provided for @nessunaSchedaDesc.
  ///
  /// In it, this message translates to:
  /// **'Tocca il pulsante + per creare la tua prima scheda di allenamento'**
  String get nessunaSchedaDesc;

  /// No description provided for @nomeSchedaHint.
  ///
  /// In it, this message translates to:
  /// **'Nome scheda (es. Scheda A - Spinta)'**
  String get nomeSchedaHint;

  /// No description provided for @aggiungiEsercizio.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi esercizio'**
  String get aggiungiEsercizio;

  /// No description provided for @selezionaEsercizio.
  ///
  /// In it, this message translates to:
  /// **'Scegli esercizio'**
  String get selezionaEsercizio;

  /// No description provided for @labelSerie.
  ///
  /// In it, this message translates to:
  /// **'Serie'**
  String get labelSerie;

  /// No description provided for @labelRep.
  ///
  /// In it, this message translates to:
  /// **'Ripetizioni'**
  String get labelRep;

  /// No description provided for @labelSec.
  ///
  /// In it, this message translates to:
  /// **'Secondi'**
  String get labelSec;

  /// No description provided for @labelPesoKg.
  ///
  /// In it, this message translates to:
  /// **'Peso (kg)'**
  String get labelPesoKg;

  /// No description provided for @labelPausaSec.
  ///
  /// In it, this message translates to:
  /// **'Pausa (sec)'**
  String get labelPausaSec;

  /// No description provided for @labelNote.
  ///
  /// In it, this message translates to:
  /// **'Note (opzionale)'**
  String get labelNote;

  /// No description provided for @noteHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Tieni lo stesso peso finché non chiudi 3x8'**
  String get noteHint;

  /// No description provided for @sessioneLibera.
  ///
  /// In it, this message translates to:
  /// **'Sessione libera'**
  String get sessioneLibera;

  /// No description provided for @terminaAllenamento.
  ///
  /// In it, this message translates to:
  /// **'Termina'**
  String get terminaAllenamento;

  /// No description provided for @aggiungiSerie.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi serie'**
  String get aggiungiSerie;

  /// No description provided for @allenamentoSalvato.
  ///
  /// In it, this message translates to:
  /// **'Allenamento salvato nello storico!'**
  String get allenamentoSalvato;

  /// No description provided for @nessunEsercizioAllenamento.
  ///
  /// In it, this message translates to:
  /// **'Nessun esercizio inserito. Tocca + per iniziare!'**
  String get nessunEsercizioAllenamento;

  /// No description provided for @fraseDelGiorno.
  ///
  /// In it, this message translates to:
  /// **'Frase motivazionale'**
  String get fraseDelGiorno;

  /// No description provided for @avviaAllenamento.
  ///
  /// In it, this message translates to:
  /// **'Inizia allenamento'**
  String get avviaAllenamento;

  /// No description provided for @avviaDaScheda.
  ///
  /// In it, this message translates to:
  /// **'Avvia da scheda'**
  String get avviaDaScheda;

  /// No description provided for @scegliScheda.
  ///
  /// In it, this message translates to:
  /// **'Scegli una scheda'**
  String get scegliScheda;

  /// No description provided for @nessunaSchedaDisponibile.
  ///
  /// In it, this message translates to:
  /// **'Nessuna scheda creata. Vai nella sezione Schede per crearne una!'**
  String get nessunaSchedaDisponibile;

  /// No description provided for @storicoAllenamenti.
  ///
  /// In it, this message translates to:
  /// **'Ultimi allenamenti'**
  String get storicoAllenamenti;

  /// No description provided for @nessunAllenamento.
  ///
  /// In it, this message translates to:
  /// **'Nessun allenamento registrato. Inizia oggi!'**
  String get nessunAllenamento;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
