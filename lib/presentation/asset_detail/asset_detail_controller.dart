import 'package:cryptoinsightaflutter/presentation/asset_detail/asset_detail_state.dart';
import 'package:cryptoinsightaflutter/domain/price_history.dart';
import 'package:cryptoinsightaflutter/domain/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/asset_repository.dart';
import '../../domain/asset.dart';


//.family quando devo passare un parametro (asset in questo caso)
final assetDetailProvider = StateNotifierProvider.autoDispose.family<AssetDetailController, AssetDetailState, Asset>((ref, asset) {
  final repository = ref.watch(assetRepositoryProvider);
  return AssetDetailController(repository, asset);
});

class AssetDetailController extends StateNotifier<AssetDetailState> {
  final AssetRepository _repository;
  final Asset assetSelezionato;


  AssetDetailController(this._repository, this.assetSelezionato) : super(AssetDetailState.initial()) {
    print("Init");
    caricaDatiDettaglio();
  }

  Future<void> caricaDatiDettaglio() async {
    try{
      state = state.copyWith(isLoading: true, error: null);
      PriceHistory ultimoPrezzoDisponibile;
      double prezzoAttuale = 0.0;
      double pnlPercentualeAsset = 0.0;
      double variazioneAsset = 0.0;
      double pnlPercentualeMioAndamento = 0.0;
      double pnlValoreMioAndamento = 0.0;
      double investimentoTotale = 0.0;
      double mediaAcquisto = 0.0;
      double qtaRimasta = 0.0;


      List<PriceHistory> storicoAsset = await _repository.ottieniPrezziAssetByAsset(assetSelezionato.asseId!);
      List<Transaction> transazioniAsset = [];
      if(storicoAsset.isNotEmpty)
      {
        transazioniAsset = await _repository.getTransactionsByAsset(assetSelezionato.asseId!);
        ultimoPrezzoDisponibile = storicoAsset.last;
        prezzoAttuale = ultimoPrezzoDisponibile.prhiPrezzo;
        print("prezzoAttulae: ${prezzoAttuale}");
        (variazioneAsset, pnlPercentualeAsset) = await aggiornaPnLAsset(assetSelezionato, ultimoPrezzoDisponibile);
        (pnlPercentualeMioAndamento, pnlValoreMioAndamento, investimentoTotale, mediaAcquisto, qtaRimasta) = aggiornaPnLMioAndamento(assetSelezionato, ultimoPrezzoDisponibile, transazioniAsset);
      }

      state = AssetDetailState(
        prezzoCorrente: prezzoAttuale,
        pnlPercentualeOggi: pnlPercentualeAsset,
        quantitaPosseduta: qtaRimasta,
        prezzoMedioCarico: mediaAcquisto,
        investimentoTotale: investimentoTotale,
        pnlMonetario: pnlValoreMioAndamento,
        pnlPercentuale: pnlPercentualeMioAndamento,
        storicoPrezzi: storicoAsset,
        transazioni: transazioniAsset,
        isLoading: false,
        variazioneOggiAsset: variazioneAsset
      );

    }catch (e) {
      state = AssetDetailState.initial().copyWith(isLoading: false, error: e.toString());
    }

  }

  aggiornaPnLAsset(Asset assetSelezionato, PriceHistory ultimoPrezzoDisponibile) async {
    PriceHistory? prezzoIeriAggiornato = await _repository.getYesterdayPrice(assetSelezionato.asseId!, ultimoPrezzoDisponibile.prhiDataOra);
    var pnlPercentuale = 0.0;
    var variazioneAsset = 0.0;
    if (ultimoPrezzoDisponibile != null && prezzoIeriAggiornato != null && prezzoIeriAggiornato.prhiDataOra > 0.0) {
      pnlPercentuale = ((ultimoPrezzoDisponibile.prhiPrezzo - prezzoIeriAggiornato.prhiPrezzo) / prezzoIeriAggiornato.prhiPrezzo) * 100;
      variazioneAsset = ultimoPrezzoDisponibile.prhiPrezzo - prezzoIeriAggiornato.prhiPrezzo;
    }

    return (variazioneAsset, pnlPercentuale);
  }

  aggiornaPnLMioAndamento(Asset assetSelezionato, PriceHistory ultimoPrezzoDisponibile, List<Transaction> transazioniAsset) {

    final buyTransaction = transazioniAsset.where((transazione) => transazione.tranTipo.toUpperCase() == 'BUY');
    final sellTransaction = transazioniAsset.where((transazione) => transazione.tranTipo.toUpperCase() == 'SELL');

    double qtaAssetAcquistata = 0.0;
    double spesaTotale = 0.0;
    double qtaAssetTotale = 0.0;

    for (var transazione in buyTransaction) {
      qtaAssetAcquistata += transazione.tranQta;
      spesaTotale += transazione.tranQta * transazione.tranPrezzoUnitario;
    }

    qtaAssetTotale = qtaAssetAcquistata;

    for (var transazione in sellTransaction){
      qtaAssetTotale -= transazione.tranQta;
    }
    double prezzoMedio = spesaTotale/qtaAssetAcquistata;
    double pnlValore = (ultimoPrezzoDisponibile.prhiPrezzo - prezzoMedio) * assetSelezionato.asseQtaPosseduta;
    double pnlPercentuale = 0.0;
    if(prezzoMedio > 0)
    {
      pnlPercentuale = (ultimoPrezzoDisponibile.prhiPrezzo - prezzoMedio) / prezzoMedio * 100;
    }

    return (pnlPercentuale, pnlValore, spesaTotale, prezzoMedio, qtaAssetTotale);
  }

  Future<void> eliminaTransazione(transazione) async {
    try {
      // l'eliminazione sul database
      await _repository.eliminaTransazioneEAggiornaAsset(transazione);

    } catch (e) {
      state = state.copyWith(error: "Impossibile eliminare: $e");
    }
  }
}

