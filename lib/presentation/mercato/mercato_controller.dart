import 'dart:developer' as developer;

import 'package:cryptoinsightaflutter/domain/price_history.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/asset_repository.dart';
import '../../domain/asset.dart';
import 'mercato_state.dart';

final mercatoProvider = StateNotifierProvider.autoDispose<MercatoController, MercatoState>((ref) {
  final repository = ref.watch(assetRepositoryProvider);
  return MercatoController(repository);
});

class MercatoController extends StateNotifier<MercatoState> {
  final AssetRepository _repository;

  MercatoController(this._repository) : super(MercatoState.initial()) {
    caricaPrezziMercato();
  }

  Future<void> caricaPrezziMercato() async {
    Map<int, double> mappePercentualiAssets = {};
    Map<int, double> mappePrezzoAssets = {};
    try{
      state = state.copyWith(isLoading: true, error: null);

      final assetNonPosseduti = await _repository.ottieniAssetNonPosseduti();

      for (var asset in assetNonPosseduti) {
        developer.log("Sincronizzo mercato per: ${asset.asseTicker}", name: "appl");
        await _repository.recuperaEMemorizzaPrezziAssetByAsset(asset);

        final ultimoPrezzoRecord = await _repository.ottieniUltimoPrezzoAsset(asset.asseId!);
        final prezzoLive = ultimoPrezzoRecord?.prhiPrezzo ?? 0.0;


        var pnlPercentuale = 0.0;
        if (ultimoPrezzoRecord != null) {
          PriceHistory? prezzoIeriAggiornato = await _repository.getYesterdayPrice(
            asset.asseId!,
            ultimoPrezzoRecord.prhiDataOra,
          );
          if (prezzoIeriAggiornato != null) {
            pnlPercentuale = ((prezzoLive - prezzoIeriAggiornato.prhiPrezzo) / prezzoIeriAggiornato.prhiPrezzo) * 100;
          }
        }

        mappePercentualiAssets[asset.asseId!] = pnlPercentuale;
        mappePrezzoAssets[asset.asseId!] = prezzoLive;


      }

      state = state.copyWith(
        assetNonPosseduti: assetNonPosseduti,
        prezziAssets: mappePrezzoAssets,
        pnlPercentualeAssets: mappePercentualiAssets,
        isLoading: false,
        error: null,
      );



    }catch(e, stack) {
      developer.log("Errore nel controller mercato: $e", stackTrace: stack, name: "appl");
      state = state.copyWith(isLoading: false, error: e.toString());
    }


  }
}