import '../../domain/asset.dart';

class MercatoState {
  final List<Asset> assetNonPosseduti;
  final Map<int,double> pnlPercentualeAssets;
  final Map<int,double> prezziAssets;
  final bool isLoading;
  final String? error;

  MercatoState({
    required this.assetNonPosseduti,
    required this.pnlPercentualeAssets,
    required this.prezziAssets,
    required this.isLoading,
    this.error,
  });

  factory MercatoState.initial() {
    return MercatoState(
      assetNonPosseduti: [],
      pnlPercentualeAssets: {},
      prezziAssets: {},
      isLoading: true,
      error: null,
    );
  }

  MercatoState copyWith({
    List<Asset>? assetNonPosseduti,
    Map<int,double>? pnlPercentualeAssets,
    Map<int,double>? prezziAssets,
    bool? isLoading,
    String? error,
  }) {
    return MercatoState(
      assetNonPosseduti: assetNonPosseduti ?? this.assetNonPosseduti,
      pnlPercentualeAssets: pnlPercentualeAssets ?? this.pnlPercentualeAssets,
      prezziAssets: prezziAssets ?? this.prezziAssets,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}