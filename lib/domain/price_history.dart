class PriceHistory {
  final int? prhiId;
  final int asseId;
  final double prhiPrezzo;
  final int prhiDataOra;

  const PriceHistory({
    this.prhiId,
    required this.asseId,
    required this.prhiPrezzo,
    required this.prhiDataOra,
  });

  factory PriceHistory.fromMap(Map<String, dynamic> map) {
    // blocco per bug di conversione da int a date time
    final dataGrezza = map['PRHI_dataOra'];
    int dataCalcolata;

    if (dataGrezza is int) {
      dataCalcolata = dataGrezza;
    } else if (dataGrezza is String) {
      dataCalcolata = int.parse(dataGrezza);
    } else {
      dataCalcolata = DateTime.now().millisecondsSinceEpoch;
    }

    return PriceHistory(
      prhiId: map['PRHI_Id'] as int?,
      asseId: map['PRAS_Id'] as int,
      prhiPrezzo: (map['PRHI_prezzo'] as num).toDouble(),
      prhiDataOra: dataCalcolata,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (prhiId != null) 'PRHI_Id': prhiId,
      'PRAS_Id': asseId,
      'PRHI_prezzo': prhiPrezzo,
      'PRHI_dataOra': prhiDataOra,
    };
  }


}