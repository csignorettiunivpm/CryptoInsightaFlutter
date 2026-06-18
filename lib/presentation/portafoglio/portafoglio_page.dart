import 'package:cryptoinsightaflutter/presentation/portafoglio/portafoglio_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/asset_repository.dart';
import '../../domain/asset.dart';
import 'portafoglio_state.dart';
import '../../theme/app_colors.dart';
import '../components/asset_performance.dart';
import '../components/chart.dart';
import '../mercato/mercato_controller.dart';
import '../struttura_app/bottom_nav_bar.dart';
import 'owned_assets_list.dart';


class Portafogliopage extends ConsumerWidget{
  const Portafogliopage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(portafoglioProvider);
    final controller = ref.read(portafoglioProvider.notifier);

    ref.listen(navigationIndexProvider, (previous, next) {
      if (next == 0 && previous != 0) {
        ref.invalidate(portafoglioProvider);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimaryColor,
      //const dice a flutter: non ricostruire graficamente il componente, tanto non cambia
      // però volendo può cambiare i dati all'interno
      body: SafeArea(
        child: state.isLoading
            ? const Center(
          child: CircularProgressIndicator(color: AppColors.positiveTrend),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AssetPerformance(valoreTotale: state.valoreTotale, variazioneValoreTotale:state.pnlTotale , percentualeTotale: state.pnlPercentualeTotale),
              const SizedBox(height: 24),
              Chart(datiGrafico: state.listaGiornoValorePortafoglio),
              const SizedBox(height: 24),
              OwnedAssetsList(listaAsset: state.assetsPosseduti, mappaPnlValoriAssets: state.pnlValoreAssets, mappaPnlPercentualiAssets: state.pnlPercentualeAssets,
                onTapDeleteAsset: (Asset asset) async {
                  return await showDialog<bool>(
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
                          'Sei sicuro di voler eliminare definitivamente l asset ${asset.asseNome}:${asset.asseTicker} dal tuo portafoglio? verranno eliminate anche tutte le transazioni ad esso associate',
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
                              //per ritornare il valore
                              Navigator.of(contextDialog).pop(true);
                              await controller.eliminaAssetOnClick(asset);

                              ref.invalidate(portafoglioProvider);
                              ref.invalidate(mercatoProvider);

                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Asset rimosso.'), backgroundColor: Colors.redAccent));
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
            ],
          ),
        ),
      ),
    );
  }
}