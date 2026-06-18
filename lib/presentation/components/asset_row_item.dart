import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/asset.dart';
import '../../theme/app_colors.dart';
import '../add_transaction/add_transaction_page.dart';
import '../asset_detail/asset_detail_page.dart';
import '../mercato/mercato_controller.dart';
import '../portafoglio/portafoglio_controller.dart';

class AssetRowItem extends ConsumerWidget{
  final Asset asset;
  final double pnlValore;
  final double pnlPercentuale;
  final Function(Asset asset)? onTapDeleteAsset;
  const AssetRowItem({super.key, required this.asset, required this.pnlValore, required this.pnlPercentuale, this.onTapDeleteAsset});
  @override
  Widget build(BuildContext context, WidgetRef ref) {


    if (asset.asseQtaPosseduta > 0) {
      return Dismissible(key: Key(asset.asseId.toString()),
        background: Container(
          color: AppColors.negativeTrend,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        child: _buildRiga(
            asset, pnlValore, pnlPercentuale, onTapDeleteAsset, context, ref),
        confirmDismiss: (direction) async {
          // Il callback deve restituire un Future<bool?>
          // Se la funzione onTapDeleteAsset restituisce true o false, Flutter saprà cosa fare
          final confermato = await onTapDeleteAsset?.call(asset);
          return confermato ?? false;
        },
      );
    }else{
      return _buildRiga(asset, pnlValore, pnlPercentuale, onTapDeleteAsset, context, ref);
    }


  }

  Widget _buildRiga(Asset asset, double pnlValore, double pnlPercentuale, Function(Asset asset)? onTapDeleteAsset, BuildContext context, WidgetRef ref) {
    return InkWell(
      // Rende l'intera riga cliccabile con un feedback visivo sfumato al tocco
      onTap: () {
        // Navigazione standard in Flutter: apre la pagina di dettaglio passandogli l'asset selezionato
        Navigator.of(context).push(
          MaterialPageRoute(
              builder: (context) => AssetDetailPage(asset: asset)
          ),
        );
      },
      child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 4.0),
          child: Row(
            children: [
              //ICONA
              asset.asseIconUrl.isNotEmpty ? ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Image.network(
                  asset.asseIconUrl,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover, // Adatta l'immagine all'interno del cerchio senza distorcerla
                  // Gestione dell'errore di caricamento (se internet salta o l'URL non è valido)
                  errorBuilder: (context, error, stackTrace) {
                    return CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFF1C2541),
                      child: Text(
                        asset.asseTicker.substring(0, 1).toUpperCase(),
                        style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    );
                  },
                  // caricamento nel mentre che scarico da internet
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const SizedBox(
                      width: 44,
                      height: 44,
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.positiveTrend),
                      ),
                    );
                  },
                ),
              ) : CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFF1C2541),
                child: Text(
                  asset.asseTicker.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // TESTI
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    asset.asseTicker,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    asset.asseNome,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),

              const Spacer(), // Con questo sposto tutto il blocco successivo (dei PnL) all'estrema destra

              // PnL
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '€ ${pnlValore.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text( '${pnlPercentuale.toStringAsFixed(2)} %',
                    style: TextStyle(
                      color: (pnlPercentuale >= 0) ? AppColors.positiveTrend : AppColors.negativeTrend,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  //con "..." posso mettere più widget insieme
                  if (asset.asseQtaPosseduta == 0) ... [
                    const SizedBox(height: 2),
                    Container(
                      width: 30,  // Larghezza del cerchio
                      height: 30, // Altezza del cerchio
                      decoration: const BoxDecoration(
                        color: CupertinoColors.lightBackgroundGray,
                        shape: BoxShape.circle,   // Forza il contenitore a essere un cerchio perfetto
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero, // Azzera i margini interni per centrare la croce
                        icon: const Icon(
                          Icons.add,
                          color: AppColors.widgetBoxColor,
                          size: 20,
                        ),
                        onPressed: () async {
                          final risultato = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(
                              builder: (_) => AggiungiTransazionePage(asset: asset),
                            ),
                          );
                          //quando si chiude AggiungiTransazionePage, si ritorna un valore "ture" o "null"
                          // se ritorna true, vuol dire che ha inserito una tran perciò refresho il dettail
                          if (risultato == true) {
                            Navigator.of(context).pop();
                            //controller.caricaDatiDettaglio();
                            ref.invalidate(portafoglioProvider);
                            ref.invalidate(mercatoProvider);
                          }
                        },
                      ),
                    ),
                  ]
                ],
              ),
              if (asset.asseQtaPosseduta > 0) ... [
                //PULSANTE ELIMINA
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 45,
                      child: Center(
                        child: InkWell(
                          onTap: () {
                            onTapDeleteAsset?.call(asset);
                          },
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.negativeTrend, // Il rosso del bottone
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(Icons.close, color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              ]

            ],
          )
      ),
    );
  }
}