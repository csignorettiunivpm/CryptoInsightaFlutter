import '../../domain/price_history.dart';
import '../../domain/transaction.dart';

class AssetDetailState {
  final double prezzoCorrente;
  final double pnlPercentualeOggi;
  final double variazioneOggiAsset;
  final double quantitaPosseduta;
  final double prezzoMedioCarico;
  final double investimentoTotale;
  final double pnlMonetario;
  final double pnlPercentuale;
  final List<PriceHistory> storicoPrezzi;
  final List<Transaction> transazioni;
  final bool isLoading;
  final String? error;

  AssetDetailState({
    required this.prezzoCorrente,
    required this.pnlPercentualeOggi,
    required this.variazioneOggiAsset,
    required this.quantitaPosseduta,
    required this.prezzoMedioCarico,
    required this.investimentoTotale,
    required this.pnlMonetario,
    required this.pnlPercentuale,
    required this.storicoPrezzi,
    required this.transazioni,
    required this.isLoading,
    this.error,
  });

  factory AssetDetailState.initial() {
    return AssetDetailState(
      prezzoCorrente: 0.0,
      pnlPercentualeOggi: 0.0,
      variazioneOggiAsset: 0.0,
      quantitaPosseduta: 0.0,
      prezzoMedioCarico: 0.0,
      investimentoTotale: 0.0,
      pnlMonetario: 0.0,
      pnlPercentuale: 0.0,
      storicoPrezzi: [],
      transazioni: [],
      isLoading: true,
      error: null,
    );
  }

  AssetDetailState copyWith({
    double? prezzoCorrente,
    double? pnlPercentualeOggi,
    double? pnlValoreOggi,
    double? quantitaPosseduta,
    double? prezzoMedioCarico,
    double? investimentoTotale,
    double? pnlMonetario,
    double? pnlPercentuale,
    List<PriceHistory>? storicoPrezzi,
    List<Transaction>? transazioni,
    bool? isLoading,
    String? error
  }) {
    return AssetDetailState(
      prezzoCorrente: prezzoCorrente ?? this.prezzoCorrente,
      pnlPercentualeOggi: pnlPercentualeOggi ?? this.pnlPercentualeOggi,
        variazioneOggiAsset: pnlValoreOggi ?? this.variazioneOggiAsset,
      quantitaPosseduta: quantitaPosseduta ?? this.quantitaPosseduta,
      prezzoMedioCarico: prezzoMedioCarico ?? this.prezzoMedioCarico,
      investimentoTotale: investimentoTotale ?? this.investimentoTotale,
      pnlMonetario: pnlMonetario ?? this.pnlMonetario,
      pnlPercentuale: pnlPercentuale ?? this.pnlPercentuale,
      storicoPrezzi: storicoPrezzi ?? this.storicoPrezzi,
      transazioni: transazioni ?? this.transazioni,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error
    );
  }
}