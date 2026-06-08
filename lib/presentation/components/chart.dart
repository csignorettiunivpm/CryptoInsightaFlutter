
import 'package:cryptoinsightaflutter/theme/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/price_history.dart';


class Chart extends StatelessWidget {

  final List<PriceHistory> datiGrafico;
  final double? prezzoMedioAcquisto;
  const Chart({super.key, required this.datiGrafico, this.prezzoMedioAcquisto});
  static const List<String> mesi = [
    'gen', 'feb', 'mar', 'apr', 'mag', 'giu',
    'lug', 'ago', 'set', 'ott', 'nov', 'dic'
  ];
  @override
  Widget build(BuildContext context) {
    final ScrollController graficoScrollController = ScrollController();



    //Lista di FLSpot è la lista di oggetti che accetta questa libreria "FL Chart"
    //di conseguenza devo mappare i miei "datiGrafico" in una lista di FLSpot
    // posizione -> PriceHistory
    final List<FlSpot> puntiGrafico = datiGrafico.asMap().entries.map((giornoValore)
    {
      final int index = giornoValore.key;               // Posizione (0, 1, 2)
      final PriceHistory record = giornoValore.value;   // Oggetto PriceHistory
      return FlSpot(index.toDouble(), record.prhiPrezzo);
    }).toList();

    var minY= 0.0;
    var maxY = 0.0;

    if (puntiGrafico.isNotEmpty) {
      //min e max assoluti
      minY = puntiGrafico.map((s) => s.y).reduce((a, b) => a < b ? a : b);
      maxY = puntiGrafico.map((s) => s.y).reduce((a, b) => a > b ? a : b);

      //  Se è presente il prezzo medio, allarghiamo il range geometrico per includerlo
      if (prezzoMedioAcquisto != null) {
        if (prezzoMedioAcquisto! < minY)
          minY = prezzoMedioAcquisto!;
        if (prezzoMedioAcquisto! > maxY)
          maxY = prezzoMedioAcquisto!;
      }

      //  Creiamo un margine superiore (20% del range di prezzo)
      double margineSuperiore = (maxY - minY) * 0.20;
      if (margineSuperiore == 0) margineSuperiore = 50; // se il prezzo è costante

      maxY = maxY + margineSuperiore; // Alza il bordo superiore del grafico
      //clamp me lo fa fermare a 0 in caso andasse sotto 0
      minY = (minY - (margineSuperiore * 0.5)).clamp(0, double.infinity); // Abbassa un po' il bordo inferiore
    }
    print(puntiGrafico.length);

    return Container(
      width: double.infinity, //largo tutto schermo
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.widgetBoxColor, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('Performance', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox( //contenitore per avvolgere il grafico altimenti si espanderebbe a baghina
            height: 280, //altezza grafico
            width: double.infinity, //largo tutto schermo
            child:
            puntiGrafico.isEmpty
            ? const Center(child: Text('Nessun dato disponibile', style: TextStyle(color: Colors.white54)))
            : Scrollbar(
              controller: graficoScrollController,

              thumbVisibility: puntiGrafico.length > 3, // Rende la barra di scorrimento visibile solo se abbiamo più di 6 punti
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal, // ABILITA LO SCORRIMENTO ORIZZONTALE
                child: SizedBox(
                  // LARGHEZZA DINAMICA: Ogni punto occupa 25 pixel, in questo modo più punti ho, più posso scorrere il grafico
                  // Se ci sono solo 2 punti non si rimpicciolisce grazie al .clamp che prende la larghezza dello schermo
                  //MediaQuery.of(context).size.width rileva la larghezza dello schermo
                  // - 64 per il padding: (16*2=32 + 16*2=32)=64 della pagina
                  //10000.0 è semplicemente un massimo di sicurezza per non far crashare la memoria del telefono se l'utente dovesse accumulare migliaia di transazioni negli anni
                  width: (puntiGrafico.length * 5.0).clamp(
                    MediaQuery.of(context).size.width - 64, 10000.0,
                  ),
                  child: LineChart(
                    LineChartData(
                      minX: 0, //minimo di punti 0
                      maxX: (puntiGrafico.length - 1).toDouble(), //massimo di punti = alla lunghezza del mio array di PriceHistory
                      minY:minY,
                      maxY: maxY,
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          // Sfondo del tag
                          getTooltipColor: (touchedSpot) => const Color(0xFF1C2541),
                          //stringe il tag a rimanere dentro i bordi del grafico senza mai sforare!
                          fitInsideVertically: true,   // Se il punto è in alto, sposta il tag sotto al punto
                          fitInsideHorizontally: true, // Se il punto è all'estremità, sposta il tag di lato
                        ),
                      ),
                      gridData: const FlGridData(show: true),
                      titlesData: FlTitlesData(
                        show: true,
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),   // no i numeri in alto
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), // no i numeri a destra
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 45, // Spazio riservato a sinistra per i numeri del prezzo
                            getTitlesWidget: leftTitlesWidget, // Funzione che ho creato per dare stile alle etichette dei prezzi
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30, // Spazio riservato in basso per le date
                            interval: puntiGrafico.length > 15 ? 33 : 10, //serve a dire alla libreria: "Fai salti di una unità esatta (1, 2, 3...) quando calcoli
                            // le etichette in basso, ignorando tutti i numeri decimali intermedi"
                            //questo perchè se non lo mettessi, la libreria potrebbe calcolare
                            //ogni 0.0 0.2 0.4 0.6
                            //eseguendo nella funzione custom sotto value.toInt() l'indice (index) diventerebbe sempre 0 prendendomi e mettendo
                            //più volte la stessa data, cosa che non voglio! (bug risolto)
                            getTitlesWidget: (value, meta) => bottomTitlesWidget(value, meta, datiGrafico),// Funzione che ho creato per dare stile alle etichette delle date
                          ),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: const Border(
                          left: BorderSide(
                            color: CupertinoColors.lightBackgroundGray,
                            width: 1.5,               // Spessore della linea dell'asse
                          ),
                          bottom: BorderSide(
                            color: CupertinoColors.lightBackgroundGray,
                            width: 1.5,               // Spessore della linea dell'asse
                          ),
                          top: BorderSide.none,    // Rimuove la linea in alto
                          right: BorderSide.none,  // Rimuove la linea a destra
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: puntiGrafico,
                          isCurved: true,
                          color: AppColors.positiveTrend,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [const Color(0xFF38B000).withOpacity(0.3), const Color(0xFF38B000).withOpacity(0.0)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                      extraLinesData: ExtraLinesData(
                        horizontalLines: [
                          if (prezzoMedioAcquisto != null && prezzoMedioAcquisto! > 0)
                            HorizontalLine(
                              y: prezzoMedioAcquisto!,
                              color: const Color(0xFF3A86FF),
                              strokeWidth: 1.5,               // Spessore della linea
                              dashArray: [6, 4],              // [lunghezza tratto, lunghezza spazio vuoto]
                              label: HorizontalLineLabel(
                                show: true,
                                alignment: Alignment.topRight, // Posiziona la scritta in alto a destra sopra la linea
                                style: const TextStyle(
                                  color: Color(0xFF3A86FF),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                labelResolver: (line) => 'Media acquisto: €${line.y.toStringAsFixed(2)}',
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      )
    );
  }

  // Personalizzazione dei testi dell'asse Y
  static Widget leftTitlesWidget(double value, TitleMeta meta) {
    String testoPrezzo;

    if (value >= 1000) {
      // formatto il prezz, se  è 55300, diventa 55.3k. Se è 55000 diventa 55k
      double inK = value / 1000;
      //55,000 / 0 ha resto 0 quind = 0 -> 0 cifre dopo la virgola, mentre 55,300 / 1 ha resto 0,300 quindi = 1 ->  1 cifra dopo la virga
      testoPrezzo = '${inK.toStringAsFixed(inK % 1 == 0 ? 0 : 1)}k';
    } else {
      // Per prezzi sotto i 1000 euro mostra il numero normale
      testoPrezzo = value.toStringAsFixed(0);
    }

    return SideTitleWidget(
      meta: meta,
      space: 6,
      child: Text(
        testoPrezzo,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // Personalizzazione dei testi dell'asse X
  static Widget bottomTitlesWidget(double value, TitleMeta meta, List<PriceHistory> datiGrafico) {
    final int index = value.toInt();

    // Se l'indice calcolato da fl_chart è fuori dai limiti della lista, non disegna nulla
    //A volte, per creare i margini iniziali o finali dell'asse, la libreria potrebbe passare un valore negativo (es. -1.0) o un valore superiore all'ultimo elemento facendomi crashare l'app per
    //via dell'istruzione successiva
    if (index < 0 || index >= datiGrafico.length) {
      //.shrink() ritorna una box il più piccola possibile
      return const SizedBox.shrink();
    }

    PriceHistory storicoGiorno = datiGrafico[index];
    final dataOra = DateTime.fromMillisecondsSinceEpoch(storicoGiorno.prhiDataOra);
    final String dataFormattata = '${dataOra.day} ${mesi[dataOra.month - 1]} ${dataOra.year}';

    return SideTitleWidget(
      meta: meta,
      space: 8,
      child: Text(
        dataFormattata,
        style: const TextStyle(
          color: Color(0xFF8D99AE),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }


}

