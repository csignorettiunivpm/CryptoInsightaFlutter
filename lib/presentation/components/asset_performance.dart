import 'package:cryptoinsightaflutter/theme/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/asset.dart';
import '../portafoglio/portafoglio_controller.dart';

class AssetPerformance extends StatelessWidget{
  final double valoreTotale;
  final double variazioneValoreTotale;
  final double percentualeTotale;
  final Asset? asset;

  const AssetPerformance({super.key, required this.valoreTotale, required this.variazioneValoreTotale, required this.percentualeTotale, this.asset = null});

  @override
  Widget build(BuildContext context) {
    final isPositivo = variazioneValoreTotale >= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if  (asset == null) ... [
          const Text('Valore del portafoglio totale', style: TextStyle(color: CupertinoColors.lightBackgroundGray, fontSize: 14)),
        ]
        else ... [
          Row(children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.widgetBoxColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xff2d3748),
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: asset!.asseIconUrl.isNotEmpty
                  ? Image.network(
                  asset!.asseIconUrl,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  // Se va in errore, prima lettera ticker
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Text(
                        asset!.asseTicker.isNotEmpty ? asset!.asseTicker.substring(0, 1).toUpperCase() : '?',
                        style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    );
                  },
                  // Gestione del caricamento di rete
                  loadingBuilder: (context, child, loadingProgress) {
                    // se loadingProgress è null significa che ha finito di scaricare, quindi posso mostrare il child con l'immagine
                    if (loadingProgress == null) return child;
                    //rotella che gira se non ha finito di scaricare
                    return const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.positiveTrend,
                        ),
                      ),
                    );
                  },
                )
                  // se l'URL è vuoto mostra la prima lettera del Ticker
                  : Center(
                  child: Text(
                    asset!.asseTicker.isNotEmpty ? asset!.asseTicker.substring(0, 1).toUpperCase() : '?',
                    style: const TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16), // Spazio tra l'icona e i testi

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  asset!.asseNome,
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min, // Stringe anche la riga dei tag
                  children: [
                    _costruisciBadge(asset!.asseTicker),
                    const SizedBox(width: 8),
                    _costruisciBadge(asset!.asseCategoria),
                  ],
                ),
              ],
            ),
          ],),
        ],

        const SizedBox(height: 4),
        Text('€ ${valoreTotale.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold)),
        Text(
          '${isPositivo ? '+' : ''} €${variazioneValoreTotale.toStringAsFixed(2)} (${percentualeTotale.toStringAsFixed(2)}% Oggi)',
          style: TextStyle(color: isPositivo ? AppColors.positiveTrend : AppColors.negativeTrend, fontSize: 14, fontWeight: FontWeight.w500),
        ),

      ],
    );
  }

  Widget _costruisciBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.widgetBoxColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: const Color(0xff3f4a60), // Bordo sottile del tag
          width: 0.8,
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xffcbd5e1), // Colore testo grigio chiaro
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}