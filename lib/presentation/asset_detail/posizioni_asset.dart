import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class PosizioniAsset extends StatelessWidget{
  final double qtaPosseduta;
  final double media;
  final double investimentoTotale;
  final double pnlValore;
  final double pnlPercentuale;

  const PosizioniAsset({super.key,required this.qtaPosseduta, required this.media, required this.investimentoTotale, required this.pnlValore, required this.pnlPercentuale});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.widgetBoxColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, color: Colors.white, size:20),
              SizedBox(width:8),
              Text(
                "Le tue posizioni",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
              )
            ]
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _costruisciCard(
                  "Quantità posseduta",
                  "${qtaPosseduta.toStringAsFixed(2)}",
                )
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: _costruisciCard(
                    "Media acquisto",
                    "${media.toStringAsFixed(2)}",
                  )
              ),
            ],
          ),
          const SizedBox(height: 12),
          _costruisciCard(
            "Investimento totale",
            "${investimentoTotale.toStringAsFixed(2)}",
          ),

          const SizedBox(height: 20),
          const Divider(color: CupertinoColors.inactiveGray, thickness: 2),
          const SizedBox(height: 12),
          const Text(
            'P/L',
            style: TextStyle(color: CupertinoColors.inactiveGray, fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${pnlValore >= 0 ? '+': ''}€ ${pnlValore.toStringAsFixed(2)}",
                style: TextStyle(
                  color: pnlValore >= 0 ? AppColors.positiveTrend : AppColors.negativeTrend,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              _costruisciBadge("${pnlPercentuale.toStringAsFixed(2)} %", pnlValore >= 0 ? AppColors.positiveTrend : AppColors.negativeTrend, pnlValore >= 0 ? AppColors.sfondoPositiveTrend : AppColors.sfondoNegativeTrend)
            ],
          )
        ],
      )
    );
  }

  Widget _costruisciCard(String titolo, String valore) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundPrimaryColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(titolo, style: const TextStyle(color: CupertinoColors.lightBackgroundGray, fontSize: 12)),
          const SizedBox(height: 6),
          Text(valore, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _costruisciBadge(String text, Color coloreTesto, Color coloreSfondo) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: coloreSfondo,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: coloreTesto,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }


}