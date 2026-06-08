
import 'dart:developer' as developer;

import 'package:cryptoinsightaflutter/presentation/portafoglio/portafoglio_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:sqflite/sqflite.dart' hide Transaction;

import '../../data/asset_repository.dart';
import '../../domain/asset.dart';
import '../../domain/price_history.dart';
import '../../domain/transaction.dart';

final portafoglioProvider = StateNotifierProvider.autoDispose<PortafoglioController, PortafoglioState>((ref) {
  final repository = ref.watch(assetRepositoryProvider);
  return PortafoglioController(repository);
});

// extends di StateNotifier mi permette di fare state = all'interno di questo controller
// che permetterà di mandare un segnale a tutti i widget che stanno facendo ref.watch() facendoli aggiornare
//<PortafoglioState> significa che in questo controller gestisco unicamente questo oggetto
class PortafoglioController extends StateNotifier<PortafoglioState>{
  final AssetRepository _repository;
  PortafoglioController(this._repository) : super(PortafoglioState.initial()) {
    inizializzaECalcolaTutto();
  }

  Future<void> inizializzaECalcolaTutto() async {
    print("Richiamo");
    try{
      state = state.copyWith(isLoading: true, error: null);
      final assetsPosseduti = await _repository.ottieniAssetPosseduti();
      Map<int, double> mappeValoriAsset = {};
      Map<int, double> mappePercentualiAsset = {};


      PriceHistory prezzoAggiornato;
      for(var asset in assetsPosseduti){

        await _repository.recuperaEMemorizzaPrezziAssetByAsset(asset);
        prezzoAggiornato = await _repository.ottieniUltimoPrezzoAsset(asset.asseId!) as PriceHistory;
        final calcoli = await calcolaValoriAsset(asset, prezzoAggiornato.prhiPrezzo);

        mappeValoriAsset[asset.asseId!] = calcoli['valore'] ?? 0.0;
        mappePercentualiAsset[asset.asseId!] = calcoli['percentuale'] ?? 0.0;
      }


      var (totaleAttualePortafoglio, pnlTotale, pnlPercentualeTotale) = await calcolaStatisticheTotali(assetsPosseduti);
      List<PriceHistory> listaGiornoValorePortafoglio = await popolaListaGiornoValorePortafoglio(assetsPosseduti);


      state = PortafoglioState(
        valoreTotale: totaleAttualePortafoglio,
        pnlTotale: pnlTotale,
        pnlPercentualeTotale: pnlPercentualeTotale,
        listaGiornoValorePortafoglio: listaGiornoValorePortafoglio,
        assetsPosseduti: assetsPosseduti,
        pnlValoreAssets: mappeValoriAsset,
        pnlPercentualeAssets: mappePercentualiAsset,
        isLoading: false,
      );
    }catch(e, stack){
      print("errore nell'inizializzazione del portafoglio: ${e}" );
      print(stack);
      state = PortafoglioState.initial().copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<List<PriceHistory>> popolaListaGiornoValorePortafoglio(List<Asset> listaAssets) async {
    final transazioniTotali = await _repository.getAllTransactions();

    double valorePortafoglio = 0.0;
    List<PriceHistory> listaGrafico = [];

    if (transazioniTotali.isNotEmpty) {
      const cinqueGiorniInMilli = 5 * 24 * 60 * 60 * 1000;

      // punto iniziale  a -5 giorni
      listaGrafico.add(PriceHistory(
        asseId: 0,
        prhiPrezzo: 0.0,
        prhiDataOra: transazioniTotali.first.tranDataOra - cinqueGiorniInMilli,
      ));

      final Map<int, double> mappaQuantitaAsset = {};

      //bisogna usare for perchè il foreach indexed non rispetta l'async
      for (int index = 0; index < transazioniTotali.length; index++) {
        final transazione = transazioniTotali[index];
        final assetId = transazione.trasId;
        final quantitaPrecedente = mappaQuantitaAsset[assetId] ?? 0.0;

        final controvaloreTransazione = transazione.tranQta * transazione.tranPrezzoUnitario;

        if (transazione.tranTipo.toUpperCase() == "BUY") {
          mappaQuantitaAsset[assetId] = quantitaPrecedente + transazione.tranQta;
        } else {
          mappaQuantitaAsset[assetId] = quantitaPrecedente - transazione.tranQta;
          valorePortafoglio += controvaloreTransazione;
        }

        // se la transazione ha la stessa data e ora la devo sommare alla precedente, quindi faccio il continue
        if (index < transazioniTotali.length - 1) {
          final transazioneSuccessiva = transazioniTotali[index + 1];
          if (transazione.tranDataOra == transazioneSuccessiva.tranDataOra) {
            continue; // Salta il calcolo per questo indice ed esegue il prossimo
          }
        }

        double valoreTotalePortafoglioQuelGiorno = valorePortafoglio;

        // calcolo controvalore totale in quel giorno
        for (var qtaAsset in mappaQuantitaAsset.entries) {
          final idAsset = qtaAsset.key;
          final quantitaPosseduta = qtaAsset.value;

          final prezzoAttualeRecord = await _repository.ottieniUltimoPrezzoAsset(idAsset);
          final prezzoAttualeDiQuestoAsset = prezzoAttualeRecord?.prhiPrezzo ?? 0.0;

          valoreTotalePortafoglioQuelGiorno += (quantitaPosseduta * prezzoAttualeDiQuestoAsset);
        }

        listaGrafico.add(PriceHistory(
          asseId: 0,
          prhiPrezzo: valoreTotalePortafoglioQuelGiorno,
          prhiDataOra: transazione.tranDataOra,
        ));
      }

    }
    return listaGrafico;
  }

  calcolaStatisticheTotali(List<Asset> listaAssets) async {
    double totaleInvestito = 0.0;
    double totaleAttualePortafoglio = 0.0;

    for (var asset in listaAssets) {

      final ultimoPrezzoRecord = await _repository.ottieniUltimoPrezzoAsset(asset.asseId!);
      final prezzoCorrente = ultimoPrezzoRecord?.prhiPrezzo ?? 0.0;

      // Recuperiamo le transazioni di questo specifico asset
      final transactions = await _repository.getTransactionsByAsset(asset.asseId);

      // Calcolo delle vendite (SELL)
      double sommaVendite = 0.0;
      final transazioniSell = transactions.where((t) => t.tranTipo.toUpperCase() == 'SELL');
      for (var t in transazioniSell) {
        sommaVendite += (t.tranQta * t.tranPrezzoUnitario);
      }

      // Calcolo degli acquisti (BUY)
      double sommaAcquisti = 0.0;
      final transazioniBuy = transactions.where((t) => t.tranTipo.toUpperCase() == 'BUY');
      for (var t in transazioniBuy) {
        sommaAcquisti += (t.tranQta * t.tranPrezzoUnitario);
      }

      totaleAttualePortafoglio += (prezzoCorrente * asset.asseQtaPosseduta) + sommaVendite;
      totaleInvestito += sommaAcquisti;
    }

    double pnlTotale = totaleAttualePortafoglio - totaleInvestito;
    double pnlPercentualeTotale = totaleInvestito > 0 ? (pnlTotale / totaleInvestito) * 100 : 0.0;

    return (totaleAttualePortafoglio, pnlTotale, pnlPercentualeTotale);
  }

  Future<Map<String,double>> calcolaValoriAsset(Asset asset, double prezzoCorrente) async {
    List<Transaction> transazioni = await _repository.getTransactionsByAsset(asset.asseId);

    final buyTransactions = transazioni.where((t) => t.tranTipo.toUpperCase() == "BUY");
    final sellTransactions = transazioni.where((t) => t.tranTipo.toUpperCase() == "SELL");

    double spesaTotaleReale = 0.0;
    double qtaAssetAcquistata = 0.0;

    for (var transaction in buyTransactions) {
      qtaAssetAcquistata += transaction.tranQta;
      spesaTotaleReale += transaction.tranQta * transaction.tranPrezzoUnitario;
    }

    for (var transaction in sellTransactions) {
      qtaAssetAcquistata -= transaction.tranQta;
    }


    double pnlMonetarioSulleQuoteRimaste = prezzoCorrente * qtaAssetAcquistata;


    double prezzoMedio = qtaAssetAcquistata > 0 ? spesaTotaleReale / qtaAssetAcquistata : 0.0;


    double pnlPercentuale = 0.0;
    if (prezzoMedio > 0) {
      pnlPercentuale = ((prezzoCorrente - prezzoMedio) / prezzoMedio) * 100;
    }

    // Restituiamo i due calcoli pronti per questo specifico asset
    return {
      'valore': pnlMonetarioSulleQuoteRimaste,
      'percentuale': pnlPercentuale,
    };
  }

  Future<void> eliminaAssetOnClick(Asset asset)async{

    try {
      // l'eliminazione sul database
      await _repository.eliminaAsset(asset);

    } catch (e) {
      state = state.copyWith(error: "Impossibile eliminare: $e");
    }
  }
}


