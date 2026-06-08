import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../domain/transaction.dart';
import '../../theme/app_colors.dart';

class AssetListTransactions extends StatelessWidget{
  final List<Transaction> listaTransazioni;
  final String ticker;
  final Function(Transaction transazione) onDelete;

  const AssetListTransactions({
    super.key,
    required this.listaTransazioni,
    required this.ticker,
    required this.onDelete,
  });

  static const List<String> mesi = [
    'gen', 'feb', 'mar', 'apr', 'mag', 'giu',
    'lug', 'ago', 'set', 'ott', 'nov', 'dic'
  ];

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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Transazioni asset',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(width: 55, child: Text('Tipo', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500), textAlign: TextAlign.center)),
                Expanded(child: Text('Data', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500), textAlign: TextAlign.center)),
                SizedBox(width: 55, child: Text('Qta', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500), textAlign: TextAlign.center)),
                Expanded(child: Text('Prezzo', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500), textAlign: TextAlign.center)),
                SizedBox(width: 45, child: Text('Azioni', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500), textAlign: TextAlign.center)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Divider(color: CupertinoColors.inactiveGray, thickness: 1),
          const SizedBox(height: 6),

          listaTransazioni.isEmpty
              ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Text('Nessuna transazione per ${ticker}', style: const TextStyle(color: Colors.white)),
          ):
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(), // Lascia il controllo al SingleChildScrollView esterno
            itemCount: listaTransazioni.length,
            separatorBuilder: (context, index) => const Divider(color: CupertinoColors.lightBackgroundGray, height: 24),
            itemBuilder: (context, index) {
              final transazione = listaTransazioni[index];
              final isBuy = transazione.tranTipo.toUpperCase() == 'BUY';
              final data = DateTime.fromMillisecondsSinceEpoch(transazione.tranDataOra);
              final String dataFormattata = '${mesi[data.month - 1]} ${data.day.toString().padLeft(2, '0')},\n${data.year}';

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // COLONNA 1
                  SizedBox(
                    width: 55,
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: isBuy ? AppColors.positiveTrend.withOpacity(0.15) : AppColors.negativeTrend.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isBuy ? Icons.add : Icons.remove,
                            color: isBuy ? AppColors.positiveTrend : AppColors.negativeTrend,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isBuy ? 'Buy' : 'Sell',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),

                  // COLONNA 2: DATA
                  Expanded(
                    child: Text(
                      dataFormattata,
                      style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.2),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // COLONNA 3: QUANTITÀ
                  SizedBox(
                    width: 55,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(transazione.tranQta.toStringAsFixed(5), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        Text(ticker, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),

                  // COLONNA 4: PREZZO UNITARIO
                  Expanded(
                    child: Text(
                      '€ ${transazione.tranPrezzoUnitario.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // COLONNA 5: PULSANTE ELIMINA
                  SizedBox(
                    width: 45,
                    child: Center(
                      child: InkWell(
                        onTap: () {
                          if (transazione.tranId != null) {
                            onDelete(transazione); //back propag
                          }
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
              );
            }
          ),
        ]
      )
    );
  }
}