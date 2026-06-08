
import 'package:cryptoinsightaflutter/data/asset_repository.dart';
import 'package:cryptoinsightaflutter/domain/price_history.dart';
import 'package:cryptoinsightaflutter/domain/transaction.dart';
import 'package:cryptoinsightaflutter/presentation/add_transaction/add_transaction_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/yahoo_finance_service.dart';
import '../../domain/PrezzoDTO.dart';
import '../../domain/asset.dart';

final aggiungiTransazioneProvider = StateNotifierProvider.autoDispose.family<AddTransactionController, AddTransactionState, Asset>((ref, asset) {
    final repository = ref.watch(assetRepositoryProvider);
    return AddTransactionController(repository, asset);
  },
);

class AddTransactionController extends StateNotifier<AddTransactionState>{
  final AssetRepository _repository;
  final Asset asset;

  AddTransactionController(this._repository, this.asset): super (AddTransactionState.initial());

  void impostaTipo(TipoTransazione tipo) => state = state.copyWith(tipo: tipo);

  void impostaQuantita(String valore) {
    final qta = double.tryParse(valore.replaceAll(',', '.')) ?? 0.0;
    if (state.tipo == TipoTransazione.SELL &&  (asset.asseQtaPosseduta - qta) < 0) {
      state = state.copyWith(
        errore: 'Quantità massima disponibile: ${asset.asseQtaPosseduta}',
        quantita: 0.0
      );
      return;
    }else{
      state = state.copyWith(quantita: qta);
    }

  }

  void impostaPrezzoPerUnita(String valore) {
    final parsed = double.tryParse(valore.replaceAll(',', '.')) ?? 0.0;
    state = state.copyWith(prezzoPerUnita: parsed);
  }

  void impostaNote(String note) =>
      state = state.copyWith(note: note);

  Future<bool> salvaTransazione() async {
    if (state.quantita <= 0 || state.prezzoPerUnita <= 0 ||
        state.prezzoPerUnita == null || state.quantita == null) {
      state = state.copyWith(
          errore: 'Quantità e prezzo devono essere maggiori di zero');
      return false;
    }
    state = state.copyWith(isLoading: true);

    try {
      Transaction transaction = Transaction(
          trasId: asset.asseId!,
          tranTipo: state.tipo.name,
          tranQta: state.quantita,
          tranPrezzoUnitario: state.prezzoPerUnita,
          tranDataOra: state.data,
          tranNote: state.note.isEmpty ? "" : state.note,
      );
      await _repository.insertTransazione(transaction);

      state = state.copyWith(isLoading: false, salvataggioCompletato: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errore: 'Errore durante il salvataggio: $e',
      );
      return false;
    }
  }

  Future<void> impostaData(int data) async {
    state = state.copyWith(data: data, isLoadingPrezzo: true, errore: null);
    try{
      final dataDateTime = DateTime.fromMillisecondsSinceEpoch(data);
      final fineGiornoMs = DateTime(
        dataDateTime.year,
        dataDateTime.month,
        dataDateTime.day,
        23, 59, 59,
      ).millisecondsSinceEpoch;
      PriceHistory? prezzo = await _repository.getPriceByDate(asset.asseId, data, fineGiornoMs);
      double prezzoValore = -1;
      if(prezzo == null){
        PrezzoDTO? prezzoDTO = await _repository.recuperaEMemorizzaPrezziAssetByAssetAndDate(asset, data);

        //in teoria mai ma per sicurezza lo metto
        if(prezzoDTO == null)
        {
          print("no trovato");
          prezzo = await _repository.getPriceByDate(asset.asseId, data, fineGiornoMs);
          prezzoValore = prezzo!.prhiPrezzo;
        }else{
          print("trovato ${prezzoDTO.close}");
          prezzoValore = prezzoDTO.close;
        }
      }else{
        prezzoValore = prezzo.prhiPrezzo;
      }

      state = state.copyWith(
        prezzoPerUnita: prezzoValore,
        dataSelezionata: true,
        isLoadingPrezzo: false,
      );
    }catch(e){
      state = state.copyWith(
        isLoadingPrezzo: false,
        prezzoPerUnita: 0.0,
        errore: 'Impossibile recuperare il prezzo: $e',
      );
    }
  }


}