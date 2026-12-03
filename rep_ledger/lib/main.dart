//È il punto di ingresso dell'applicazione
//Il suo compito è avviare Flutter e caricare applicazione.

import 'package:flutter/material.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RepLedgerApp());
}