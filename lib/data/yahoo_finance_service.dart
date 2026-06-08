import 'dart:convert';
import 'package:cryptoinsightaflutter/domain/price_history.dart';
import 'package:http/http.dart' as http;

import '../domain/PrezzoDTO.dart';


const String _baseUrl = "https://query1.finance.yahoo.com/v8/finance/chart/";
class YahooFinanceService{


  Future<List<PrezzoDTO>> ottieniPrezziAsset(String ticker, int? fromDateMillis) async {
    //https://query1.finance.yahoo.com/v8/finance/chart/BTC-EUR?interval=1d&period1=1779456600&period2=1779788157

    int periodoDaPrendere;

    if (fromDateMillis == null) {
      // Se nullo, calcola il timestamp di 1 anno fa
      final adessoSecondi = DateTime.now().millisecondsSinceEpoch ~/ 1000; // con il cast a int crashava
      // con la tilde significa restituire int senza bisogno del cast
      periodoDaPrendere = (adessoSecondi - (365 * 24 * 60 * 60));
    } else{
      periodoDaPrendere = (fromDateMillis ~/ 1000);
    }

    final adesso = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    return chiamaAPIeMappaRisposta(ticker,periodoDaPrendere,adesso);


  }


  Future<List<PrezzoDTO>> ottieniPrezziAssetDaDataFinoAPrimaDataDisponibile(String ticker, int? fromDateMillis, int? toDateMillis) async {

    final periodoDaPrendere = fromDateMillis! ~/ 1000;

    if(toDateMillis != null)
    {
      toDateMillis = toDateMillis ~/ 1000;
    }else{
      toDateMillis = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    }

    return chiamaAPIeMappaRisposta(ticker, periodoDaPrendere, toDateMillis);


  }
  Future<List<PrezzoDTO>> chiamaAPIeMappaRisposta(String ticker, int periodoDaPrendere, int periodo2) async {


    try {
      final url = Uri.parse('$_baseUrl$ticker').replace(
        queryParameters: {
          'interval': '1d',
          'period1': periodoDaPrendere.toString(),
          'period2': periodo2.toString(),
        },
      );
      final client = http.Client();
      try {
        final response = await client
            .get(url)
            .timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw Exception('Timeout Yahoo Finance'),
        );

        if (response.statusCode == 200) {
          final Map<String, dynamic> data = json.decode(response.body);
          final List<dynamic>? result = data['chart']['result'];

          if (result == null || result.isEmpty) return [];

          final chartResult = result[0];
          // Estrae la lista dei timestamp e dei prezzi di chiusura (close)
          final List<dynamic> timestamps = chartResult['timestamp'] ?? [];
          final List<dynamic> closes = chartResult['indicators']['quote'][0]['close'] ?? [];

          List<PrezzoDTO> historyList = [];

          // Cicla sui dati ricevuti per mappare la risposta nel nostro modello PriceHistory
          for (int i = 0; i < timestamps.length; i++) {
            // Salta i dati nulli (a volte le API restituiscono giorni vuoti per i mercati chiusi)
            if (closes[i] == null) continue;

            final int timestampSeconds = timestamps[i] as int;
            final double prezzo = (closes[i] as num).toDouble();

            historyList.add(PrezzoDTO(
              close: prezzo,
              timestamp: timestampSeconds * 1000,
            ));
          }

          return historyList;
        } else {
          throw Exception('Errore API Yahoo Finance. Codice: ${response.statusCode}, probabilmente hai selezionato una data in cui il mercato era chiuso');
        }

      } finally {
        client.close();
      }


    } catch (e) {
      throw Exception('Errore durante il recupero dello storico prezzi: $e');
    }
  }
}