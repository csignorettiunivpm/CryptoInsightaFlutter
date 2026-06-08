import 'package:cryptoinsightaflutter/presentation/asset_detail/asset_list_transactions.dart';
import 'package:cryptoinsightaflutter/presentation/asset_detail/posizioni_asset.dart';
import 'package:cryptoinsightaflutter/presentation/components/asset_performance.dart';
import 'package:cryptoinsightaflutter/presentation/components/asset_row_item.dart';
import 'package:cryptoinsightaflutter/presentation/mercato/mercato_controller.dart';
import 'package:cryptoinsightaflutter/presentation/portafoglio/portafoglio_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/asset.dart';
import '../../domain/transaction.dart';
import '../../theme/app_colors.dart';
import '../add_transaction/add_transaction_page.dart';
import '../components/chart.dart';
import '../struttura_app/bottom_nav_bar.dart';
import 'asset_detail_controller.dart';

class AssetDetailPage extends ConsumerWidget{
  final Asset asset;
  
  const AssetDetailPage({super.key, required this.asset});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailState = ref.watch(assetDetailProvider(asset));
    final controller = ref.read(assetDetailProvider(asset).notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimaryColor,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop(); // Torna indietro alla schermata precedente
          },
        ),
        title: Text(
          "CryptoInsighta",
            style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.withOpacity(0.3),
            height: 1.0,
          ),
        ),
      ),
      body: SafeArea(
        child: (detailState.isLoading) ? const Center(child: CircularProgressIndicator(color: AppColors.positiveTrend)) : (detailState.error != null) ? Center(
            child: Text('Errore: ${detailState.error}', style: const TextStyle(color: Colors.redAccent))
          ) : SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AssetPerformance(valoreTotale: detailState.prezzoCorrente, variazioneValoreTotale: detailState.variazioneOggiAsset, percentualeTotale: detailState.pnlPercentualeOggi, asset: asset),
              const SizedBox(height: 24),
              Chart(datiGrafico: detailState.storicoPrezzi, prezzoMedioAcquisto: detailState.prezzoMedioCarico),
              const SizedBox(height: 24),
              if (asset.asseQtaPosseduta > 0) ... [
                PosizioniAsset(qtaPosseduta: detailState.quantitaPosseduta, media: detailState.prezzoMedioCarico, investimentoTotale: detailState.investimentoTotale, pnlValore: detailState.pnlMonetario, pnlPercentuale: detailState.pnlPercentuale)
              ],
              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.widgetBoxColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    //LISTA TRANSAZIONI
                    AssetListTransactions(listaTransazioni: detailState.transazioni, ticker: asset.asseTicker,
                      onDelete: (Transaction transazione) async {
                        final dataOggetto = DateTime.fromMillisecondsSinceEpoch(transazione.tranDataOra);
                        final String data = "${dataOggetto.day}/${dataOggetto.month}/${dataOggetto.year}";
                        final double controvaloreInEuro = transazione.tranQta * transazione.tranPrezzoUnitario;
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (BuildContext contextDialog) {
                            return AlertDialog(
                              backgroundColor: AppColors.sfondoDialog,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              title: const Row(
                                children: [
                                  Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
                                  SizedBox(width: 8),
                                  Text('Attenzione', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ],
                              ),

                              content: Text(
                                'Sei sicuro di voler eliminare definitivamente la transazione di ${transazione.tranTipo.toUpperCase()} del $data del valore di € ${controvaloreInEuro.toStringAsFixed(2)}?',
                                style: const TextStyle(color: CupertinoColors.inactiveGray, fontSize: 14),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(contextDialog).pop(),
                                  child: const Text('Annulla', style: TextStyle(color: CupertinoColors.lightBackgroundGray, fontWeight: FontWeight.w500)),
                                ),


                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: () async {
                                    Navigator.of(contextDialog).pop();

                                    await controller.eliminaTransazione(transazione);
                                    ref.invalidate(assetDetailProvider);
                                    ref.invalidate(portafoglioProvider);
                                    ref.invalidate(mercatoProvider);

                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Transazione rimossa.'), backgroundColor: Colors.redAccent),
                                      );
                                    }
                                  },
                                  child: const Text('Elimina', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            );
                          },
                        );
                      }
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final risultato = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(
                              builder: (_) => AggiungiTransazionePage(asset: asset),
                            ),
                          );
                          //quando si chiude AggiungiTransazionePage, si ritorna un valore "ture" o "null"
                          // se ritorna true, vuol dire che ha inserito una tran perciò refresho il dettail
                          if (risultato == true) {
                            //controller.caricaDatiDettaglio();
                            ref.invalidate(assetDetailProvider);
                            ref.invalidate(portafoglioProvider);
                            ref.invalidate(mercatoProvider);
                          }
                        },
                        icon: const Icon(
                          Icons.add,
                          color: AppColors.widgetBoxColor,
                          size: 18,
                        ),
                        label: const Text(
                          'Aggiungi transazione',
                          style: TextStyle(
                            color: AppColors.widgetBoxColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.activeColor,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    )
                  ]
                )

              ),
            ]
          )
        )
      )
      // bottomNavigationBar: ClipRRect(
      //   borderRadius: const BorderRadius.only(
      //     topLeft: Radius.circular(16.0),
      //     topRight: Radius.circular(16.0),
      //   ),
      //   child: BottomNavBar(),
      // ),
    );

  }
}