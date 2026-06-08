import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../domain/asset.dart';
import '../../theme/app_colors.dart';
import '../components/asset_row_item.dart';

class ExploreAssetsList extends StatelessWidget {
  final List<Asset> listaAssetNonPosseduti;
  final Map<int, double> mappaPrezzoAsset;
  final Map<int, double> mappaPnlPercentualiAssets;

  const ExploreAssetsList(
      {super.key, required this.listaAssetNonPosseduti, required this.mappaPrezzoAsset, required this.mappaPnlPercentualiAssets});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Esplora Assets', style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Scopri e aggiungi nuovi investimenti al tuo portafoglio', style: TextStyle(color: CupertinoColors.lightBackgroundGray, fontSize: 14)),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.widgetBoxColor, borderRadius: BorderRadius.circular(12)),
          child:
          listaAssetNonPosseduti.isEmpty ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min, // Occupa solo lo spazio necessario
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Nessun asset disponibile',
                  style: TextStyle(color: Color(0xFF8D99AE), fontSize: 16),
                ),
              ],
            ),
          )
          : ListView.separated(
          shrinkWrap: true,
          // Impedisce alla lista interna di scorrere da sola,
          // lasciando il controllo al SingleChildScrollView della pagina principale
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (context, index) => const Divider(color: AppColors.backgroundPrimaryColor),
          itemBuilder: (context, index) {
            final asset = listaAssetNonPosseduti[index];
            final pnlValoreCalcolato = mappaPrezzoAsset[asset.asseId] ?? 0.0;
            final pnlPercentualeCalcolata = mappaPnlPercentualiAssets[asset.asseId] ?? 0.0;
            return AssetRowItem(asset: asset, pnlValore: pnlValoreCalcolato, pnlPercentuale:pnlPercentualeCalcolata);
          },
          itemCount: listaAssetNonPosseduti.length
          )
        ),
      ],
    );
  }
}