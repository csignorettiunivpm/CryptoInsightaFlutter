import 'package:cryptoinsightaflutter/domain/price_history.dart';

import '../../domain/asset.dart';

class PortafoglioState {
  final double valoreTotale;
  final double pnlTotale;
  final double pnlPercentualeTotale;
  final List<PriceHistory> listaGiornoValorePortafoglio;
  final List<Asset> assetsPosseduti;
  final Map<int, double> pnlValoreAssets;
  final Map<int, double> pnlPercentualeAssets;
  final bool isLoading;
  final String? error;

  PortafoglioState({
    required this.valoreTotale,
    required this.pnlTotale,
    required this.pnlPercentualeTotale,
    required this.listaGiornoValorePortafoglio,
    required this.assetsPosseduti,
    required this.pnlValoreAssets,
    required this.pnlPercentualeAssets,
    required this.isLoading,
    this.error,
  });

  factory PortafoglioState.initial() {
    return PortafoglioState(
      valoreTotale: 0.0,
      pnlTotale: 0.0,
      pnlPercentualeTotale: 0.0,
      listaGiornoValorePortafoglio: [],
      pnlValoreAssets: {},
      pnlPercentualeAssets: {},
      assetsPosseduti: [],
      isLoading: true,
    );
  }

  PortafoglioState copyWith({
    double? valoreTotale,
    double? pnlTotale,
    double? pnlPercentualeTotale,
    List<PriceHistory>? listaGiornoValorePortafoglio,
    List<Asset>? assetsPosseduti,
    Map<int,double>? pnlValoreAssets,
    Map<int,double>? pnlPercentualeAssets,
    bool? isLoading,
    String? error,
  }) {
    return PortafoglioState(
      valoreTotale: valoreTotale ?? this.valoreTotale,
      pnlTotale: pnlTotale ?? this.pnlTotale,
      pnlPercentualeTotale: pnlPercentualeTotale ?? this.pnlPercentualeTotale,
      listaGiornoValorePortafoglio: listaGiornoValorePortafoglio ?? this.listaGiornoValorePortafoglio,
      assetsPosseduti: assetsPosseduti ?? this.assetsPosseduti,
      pnlValoreAssets: pnlValoreAssets ?? this.pnlValoreAssets,
      pnlPercentualeAssets: pnlPercentualeAssets ?? this.pnlPercentualeAssets,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}