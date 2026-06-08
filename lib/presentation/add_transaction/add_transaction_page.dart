import 'package:cryptoinsightaflutter/presentation/add_transaction/add_transaction_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/asset.dart';
import '../../theme/app_colors.dart';
import 'add_transaction_controller.dart';

//ConsumerStatefulWidget è come Stateful normale + riverpod per .ref
//il Widget (immutabile, ha solo widget.asset)
class AggiungiTransazionePage extends ConsumerStatefulWidget {
  final Asset asset;

  const AggiungiTransazionePage({
    super.key,
    required this.asset
  });

  @override
  ConsumerState<AggiungiTransazionePage> createState() => _AggiungiTransazionePageState();
}
// lo State (mutabile, vive finché la pagina è aperta)
class _AggiungiTransazionePageState extends ConsumerState<AggiungiTransazionePage>{
  final _quantitaController = TextEditingController();
  final _prezzoController = TextEditingController();
  final _noteController = TextEditingController();
  final _formattatoreData = DateFormat('MM/dd/yyyy');
  final _formattatoreValuta = NumberFormat.currency(symbol: '€', decimalDigits: 2);

  //Dispose c'è solo in ConsumerStateWidget, in ConsumerWidget non c'è n'è initState nè dispose quindi
  // non si potrebbero gestire
  //mi permette di ripulire la memoria dai dati precedenti inseriti dall'utente quando
  //la pagina viene chiusa
  @override
  void dispose() {
    _quantitaController.dispose();
    _prezzoController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // Aggiorna il TextEditingController del prezzo quando lo state cambia
  //
  void _sincronizzaCampoPrezzo(double nuovoPrezzo) {
    final testo = nuovoPrezzo > 0 ? nuovoPrezzo.toStringAsFixed(2) : '';
    if (_prezzoController.text != testo) {
      _prezzoController.text = testo;
    }
  }



  Future<void> _selezionaData(BuildContext context) async {
    final stato = ref.read(aggiungiTransazioneProvider(widget.asset));
    final data = await showDatePicker(
      context: context,
      initialDate: DateTime.fromMillisecondsSinceEpoch(stato.data),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF4CAF50),
            surface: Color(0xFF1E2530),
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (data != null) {
      final controller = ref.read(aggiungiTransazioneProvider(widget.asset).notifier);
      await controller.impostaData(data.millisecondsSinceEpoch);
    }
  }

  @override
  Widget build(BuildContext context) {
    //con widget.asset dico vai a prendermi la proprietà asset che è stata passata al guscio esterno di questa pagina
    //widget me lo da a disposizione flutter proprio per fare questo
    //ref invece è proprietà globale
    //ref.watch forza a RIESEGUIRE BUILD
    final stato = ref.watch(aggiungiTransazioneProvider(widget.asset));
    //ref.read lo si fa se ti serve chiamare un metodo del controller
    final controller = ref.read(aggiungiTransazioneProvider(widget.asset).notifier);


    //ref.listen() NON RIESEGUE LA BUILD MA rimane in ascolto in background e attiva una funzione speciale a seconda di quello che succede
    // solo nel momento esatto in cui accade qualcosa di specifico
    // ref.listen si è iscritto all'osserviazione di "aggiungiTransazioneProvider" che si aspetta l'asset
    // (_,next) sono due parametri speciali, _ è lo stato precedente (che ade non mi interessa)
    // next è invece lo stato nuovo
    ref.listen(aggiungiTransazioneProvider(widget.asset), (previous, next) {

      //appena isLoadingPrezzo diventa false, ref.listen si accorge del cambio e chiama
      //_sincronizzaCampoPrezzo(next.prezzoPerUnita);
      if (!next.isLoadingPrezzo) {
        _sincronizzaCampoPrezzo(next.prezzoPerUnita);
      }

      //se la prossima qta è 0 e quella precedente era diversa da 0, e c'è un errore, allora vuol dire che è stato
      //fatto qualcosa che non va e quindi rimettto la qta = 0 anche nel box
      if (next.errore != null && next.quantita == 0.0) {
        _quantitaController.clear();
      }
      //quando il salvataggio della transaz viene impostato su true
      //ref.listen si accorge e tramite Navigator.of(context).pop(true), chiude la schermata
      //riportando l'utente alla pagina precedente
      if (next.salvataggioCompletato) {
        Navigator.of(context).pop(true);
      }

      //se qualcosa va in errore. ref.listen si accorge e tira fuori la snackbar
      if (next.errore != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errore!),
            backgroundColor: AppColors.negativeTrend,
          ),
        );
      }
    });
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimaryColor,
      body:
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildHeader(context),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.widgetBoxColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white24,
                      width: 1.5,
                    ),
                  ),
                child: SingleChildScrollView(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabelCampo('ASSET: ${widget.asset.asseTicker}'),
                      const SizedBox(height: 20),

                      _buildLabelCampo('TIPO TRANSAZIONE'),
                      const SizedBox(height: 8),
                      _buildToggleTipo(stato, controller),
                      const SizedBox(height: 20),

                      _buildLabelCampo('QUANTITÀ'),
                      const SizedBox(height: 8),

                      _buildCampoTesto(
                        textController: _quantitaController,
                        placeholder: '0.00',
                        onChanged: controller.impostaQuantita,
                        tipo: const TextInputType.numberWithOptions(decimal: true),
                      ),
                      if (stato.tipo == TipoTransazione.SELL) ... [
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: _buildLabelCampo(
                            'DISPONIBILE: ${widget.asset.asseQtaPosseduta} ${widget.asset.asseTicker}',
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),

                      _buildLabelCampo('PREZZO PER UNITÀ'),
                      const SizedBox(height: 8),
                      _buildCampoPrezzo(stato, controller),
                      const SizedBox(height: 20),

                      _buildLabelCampo('DATA'),
                      const SizedBox(height: 8),

                      _buildCampoData(context, stato),
                      const SizedBox(height: 20),

                      _buildLabelCampo('NOTE (OPZIONALE)'),
                      const SizedBox(height: 8),

                      _buildCampoNote(controller),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ]
      ),
      bottomNavigationBar: _buildFooter(stato),
    );

  }

  //FUNZIONI PER CREARE WIDGET

  _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 16,
        right: 16,
        bottom: 14,
      ),
      color: AppColors.backgroundPrimaryColor,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'Aggiungi transazione',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget? _buildFooter(AddTransactionState stato)
  {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1A2232),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'VALORE TOTALE',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formattatoreValuta.format(stato.valoreTotale),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              //se sta caricando -> stato.isLoading = true, si mette null perchè in automatico mi disabilita il pulsante
              // () => è la lambda function, ho fatto così perchè altrimenti disegnando la ui Flutter chiamerebbe subito la funzione, in questo modo invece aspetta
              onPressed: stato.isLoading ? null : () => ref.read(aggiungiTransazioneProvider(widget.asset).notifier).salvaTransazione(),
              icon: stato.isLoading
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Icon(Icons.check_circle_outline, size: 20),
              label: Text(
                stato.isLoading ? 'Salvataggio...' : 'Salva Transazione',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.white12,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  _buildLabelCampo(String s) {
    return Text(
      s,
      style: const TextStyle(
        color: Colors.white54,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildToggleTipo(
      AddTransactionState stato,
      AddTransactionController controller,
      ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: TipoTransazione.values.map((tipo) {
          final selezionato = stato.tipo == tipo;
          final etichetta = tipo == TipoTransazione.BUY ? 'Buy' : 'Sell';
          return Expanded(
            child: GestureDetector(
              onTap: () => controller.impostaTipo(tipo),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: (selezionato && stato.tipo == TipoTransazione.BUY) ? AppColors.positiveTrend : (selezionato && stato.tipo == TipoTransazione.SELL) ? AppColors.negativeTrend : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: selezionato ? Border.all(color: Colors.white24) : null,
                ),
                child: Text(
                  etichetta,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selezionato ? Colors.white : Colors.white38,
                    fontWeight: selezionato ? FontWeight.w600 : FontWeight.normal,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  _buildCampoTesto({required TextEditingController textController, required String placeholder, required void Function(String valore) onChanged, required TextInputType tipo, String? prefisso,
    bool abilitato = true}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: textController,
        keyboardType: tipo,
        onChanged: onChanged,
        enabled: abilitato,
        style: const TextStyle(color: CupertinoColors.inactiveGray, fontSize: 16),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: const TextStyle(color: CupertinoColors.inactiveGray),
          prefixText: prefisso,
          prefixStyle: const TextStyle(color: CupertinoColors.inactiveGray, fontSize: 16),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  _buildCampoPrezzo(AddTransactionState stato, AddTransactionController controller) {
    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.inactiveGray,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 16),
            child: Text(
              '€',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
          Expanded(
            child: TextField(
              controller: _prezzoController,
              enabled: false,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: const InputDecoration(
                hintText: '0.00',
                hintStyle: TextStyle(color: Colors.white),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
              ),
            ),
          ),
          if (stato.isLoadingPrezzo)
            const Padding(
              padding: EdgeInsets.only(right: 14),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.positiveTrend,
                ),
              ),
            ),
        ],
      ),
    );
  }

  _buildCampoData(BuildContext context, AddTransactionState stato) {
    return GestureDetector(
      onTap: () => _selezionaData(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Text(stato.dataSelezionata
                ? _formattatoreData.format(DateTime.fromMillisecondsSinceEpoch(stato.data))
                : 'Seleziona una data',
              style: const TextStyle(color: CupertinoColors.inactiveGray, fontSize: 16),
            ),
            const Spacer(),
            const Icon(Icons.calendar_today_outlined, color: CupertinoColors.inactiveGray, size: 18),
          ],
        ),
      ),
    );
  }

  _buildCampoNote(AddTransactionController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: _noteController,
        maxLines: 4,
        onChanged: controller.impostaNote,
        style: const TextStyle(color: CupertinoColors.inactiveGray, fontSize: 14),
        decoration: const InputDecoration(
          hintText: 'Aggiungi qualche dettaglio su questa transazione...',
          hintStyle: TextStyle(color: CupertinoColors.inactiveGray),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
      ),
    );
  }


}