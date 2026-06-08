import 'package:cryptoinsightaflutter/presentation/mercato/mercato_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../domain/asset.dart';
import '../../theme/app_colors.dart';
import '../components/asset_row_item.dart';

class OwnedAssetsList extends StatelessWidget {
  final List<Asset> listaAsset;
  final Map<int,double> mappaPnlValoriAssets;
  final Map<int,double> mappaPnlPercentualiAssets;
  final Function(Asset asset) onTapDeleteAsset;
  const OwnedAssetsList({super.key, required this.listaAsset, required this.mappaPnlValoriAssets, required this.mappaPnlPercentualiAssets, required this.onTapDeleteAsset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.widgetBoxColor, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Center(
            child: Text(
            'Top assets posseduti',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold
              ),
            ),
          ),
          const SizedBox(height: 16),

          listaAsset.isEmpty ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min, // Occupa solo lo spazio necessario
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Nessun asset posseduto',
                  style: TextStyle(color: Color(0xFF8D99AE), fontSize: 16),
                ),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const MercatoPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    'Aggiungi asset',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.positiveTrend,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
          )
          : ListView.separated(
            shrinkWrap: true,
            // Impedisce alla lista interna di scorrere da sola,
            // lasciando il controllo al SingleChildScrollView della pagina principale
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (context, index) => const Divider(color: CupertinoColors.lightBackgroundGray),
            itemBuilder: (context, index) {
              final asset = listaAsset[index];
              final pnlValoreCalcolato = mappaPnlValoriAssets[asset.asseId] ?? 0.0;
              final pnlPercentualeCalcolata = mappaPnlPercentualiAssets[asset.asseId] ?? 0.0;
              return AssetRowItem(asset: asset, pnlValore: pnlValoreCalcolato, pnlPercentuale:pnlPercentualeCalcolata, onTapDeleteAsset: onTapDeleteAsset);
            },
            itemCount: listaAsset.length
          )
        ]
      ),
    );
  }
}