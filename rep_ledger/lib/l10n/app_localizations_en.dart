// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RepLedger';

  @override
  String get navHome => 'Home';

  @override
  String get navEsercizi => 'Exercises';

  @override
  String get navSchede => 'Workouts';

  @override
  String get navImpostazioni => 'Settings';

  @override
  String get catTutte => 'All';

  @override
  String get catPetto => 'Chest';

  @override
  String get catSchiena => 'Back';

  @override
  String get catGambe => 'Legs';

  @override
  String get catSpalle => 'Shoulders';

  @override
  String get catBraccia => 'Arms';

  @override
  String get catAddome => 'Core';

  @override
  String get tipoRipetizioni => 'Reps based';

  @override
  String get tipoTempo => 'Time based (sec)';

  @override
  String get nuovoEsercizio => 'New exercise';

  @override
  String get nomeEsercizioHint => 'Exercise name (e.g. Parallel bar dips)';

  @override
  String get selezionaCategoria => 'Muscle group';

  @override
  String get selezionaTipo => 'Tracking mode';

  @override
  String get annulla => 'Cancel';

  @override
  String get salva => 'Save';

  @override
  String get nessunEsercizio => 'No exercises in this category';

  @override
  String get impAspetto => 'Appearance';

  @override
  String get impTemaScuro => 'Dark mode';

  @override
  String get impTemaScuroDesc => 'Enable dark theme to reduce eye strain';

  @override
  String get impLingua => 'App language';

  @override
  String get impLinguaDesc => 'Choose the interface language';

  @override
  String get linguaItaliano => 'Italiano';

  @override
  String get linguaInglese => 'English';

  @override
  String get nuovaScheda => 'New workout plan';

  @override
  String get modificaScheda => 'Edit workout plan';

  @override
  String get nessunaScheda => 'No workout plans yet';

  @override
  String get nessunaSchedaDesc =>
      'Tap the + button to create your first workout plan';

  @override
  String get nomeSchedaHint => 'Plan name (e.g. Push Day A)';

  @override
  String get aggiungiEsercizio => 'Add exercise';

  @override
  String get selezionaEsercizio => 'Select exercise';

  @override
  String get labelSerie => 'Sets';

  @override
  String get labelRep => 'Reps';

  @override
  String get labelSec => 'Seconds';

  @override
  String get labelPesoKg => 'Weight (kg)';

  @override
  String get labelPausaSec => 'Rest (sec)';

  @override
  String get labelNote => 'Notes (optional)';

  @override
  String get noteHint => 'E.g. Keep the same weight until you hit 3x8';

  @override
  String get sessioneLibera => 'Free workout';

  @override
  String get terminaAllenamento => 'Finish';

  @override
  String get aggiungiSerie => 'Add set';

  @override
  String get allenamentoSalvato => 'Workout saved to history!';

  @override
  String get nessunEsercizioAllenamento =>
      'No exercises added yet. Tap + to start!';

  @override
  String get fraseDelGiorno => 'Motivational quote';

  @override
  String get avviaAllenamento => 'Start workout';

  @override
  String get avviaDaScheda => 'Start from plan';

  @override
  String get scegliScheda => 'Choose a workout plan';

  @override
  String get nessunaSchedaDisponibile =>
      'No plans created yet. Go to Workouts to create one!';

  @override
  String get storicoAllenamenti => 'Recent workouts';

  @override
  String get nessunAllenamento => 'No workouts logged yet. Start today!';
}
