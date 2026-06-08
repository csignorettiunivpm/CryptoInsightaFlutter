enum TipoTransazione { BUY, SELL }

class AddTransactionState {
  final TipoTransazione tipo;
  final double quantita;
  final double prezzoPerUnita;
  final int data;
  final String note;
  final bool dataSelezionata;
  final bool isLoading;
  final bool isLoadingPrezzo;
  final bool salvataggioCompletato;
  final String? errore;

  AddTransactionState({
    required this.tipo,
    required this.quantita,
    required this.prezzoPerUnita,
    required this.data,
    required this.note,
    required this.dataSelezionata,
    required this.isLoading,
    this.isLoadingPrezzo = false,
    this.salvataggioCompletato = false,
    this.errore
  });

  factory AddTransactionState.initial(){
    return AddTransactionState(
      tipo: TipoTransazione.BUY,
      quantita: 0.0,
      prezzoPerUnita: 0.0,
      data: DateTime.now().millisecondsSinceEpoch,
      note: '',
      dataSelezionata: false,
      isLoading: false,
      isLoadingPrezzo: false,
      salvataggioCompletato: false,
      errore:null
    );
  }

  double get valoreTotale => quantita * prezzoPerUnita;

  // permettere a Riverpod di capire che lo stato è cambiato e che deve aggiornare la schermata
  //Se togliessi final e modificassi i parametri direttamente (es: state.quantita = 5;),
  // per Dart l'oggetto state rimarrebbe sempre lo stesso identico pezzo di memoria.
  // Riverpod vedrebbe lo stesso oggetto di prima e penserebbe:
  // "Non è cambiato nulla, non serve che ridisegni la UI
  AddTransactionState copyWith({
    TipoTransazione? tipo,
    double? quantita,
    double? prezzoPerUnita,
    int? data,
    String? note,
    bool? dataSelezionata,
    bool? isLoading,
    bool? isLoadingPrezzo,
    bool? salvataggioCompletato,
    String? errore,
  }) {
    return AddTransactionState(
      tipo: tipo ?? this.tipo,
      quantita: quantita ?? this.quantita,
      prezzoPerUnita: prezzoPerUnita ?? this.prezzoPerUnita,
      data: data ?? this.data,
      note: note ?? this.note,
      dataSelezionata: dataSelezionata ?? this.dataSelezionata,
      isLoading: isLoading ?? this.isLoading,
      isLoadingPrezzo: isLoadingPrezzo ?? this.isLoadingPrezzo,
      salvataggioCompletato:
      salvataggioCompletato ?? this.salvataggioCompletato,
      errore: errore,
    );
  }
}