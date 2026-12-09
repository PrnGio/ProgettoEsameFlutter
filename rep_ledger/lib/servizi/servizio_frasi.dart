// Recupera via HTTP la frase del giorno e offre un fallback offline.
//Esegue una chiamata HTTP GET verso un'API pubblica compatibile anche con Flutter Web (senza blocchi CORS).
//Se sei offline o la rete è lenta, restituisce subito una frase di riserva senza mai bloccare l'app.
import 'dart:convert';
import 'package:http/http.dart' as http;

/// Modello semplice per contenere testo e autore della frase motivazionale.
class FraseMotivazionale {
  final String testo;
  final String autore;
  final bool isOffline; // True se arriva dal fallback locale (nessuna rete)

  const FraseMotivazionale({
    required this.testo,
    required this.autore,
    this.isOffline = false,
  });
}

/// Servizio remoto HTTP per recuperare una frase motivazionale del giorno.
class ServizioFrasi {
  // Endpoint pubblico gratuito e compatibile con browser (CORS-friendly)
  static const String _urlApi = 'https://dummyjson.com/quotes/random';

  /// Richiede una frase via HTTP GET; in caso di errore/offline usa il fallback.
  Future<FraseMotivazionale> ottieniFraseDelGiorno(String codiceLingua) async {
    try {
      final risposta = await http
          .get(Uri.parse(_urlApi))
          .timeout(const Duration(seconds: 5));

      if (risposta.statusCode == 200) {
        final dati = jsonDecode(risposta.body) as Map<String, dynamic>;
        return FraseMotivazionale(
          testo: dati['quote'] as String,
          autore: dati['author'] as String,
          isOffline: false,
        );
      }
    } catch (_) {
      // Ignora errori di rete/timeout e passa al fallback offline qui sotto
    }

    // Frase di riserva garantita anche in modalità aereo
    if (codiceLingua == 'en') {
      return const FraseMotivazionale(
        testo: 'Discipline is choosing between what you want now and what you want most.',
        autore: 'Abraham Lincoln',
        isOffline: true,
      );
    }
    return const FraseMotivazionale(
      testo: 'Non c\'è la connessione, allenati e zitto!',
      autore: 'RepLedger Offline',
      isOffline: true,
    );
  }
}