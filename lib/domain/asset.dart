class Asset {
  final int? asseId; // Nullable perché quando crei un nuovo asset l'ID lo genera il DB
  final String asseNome;
  final String asseDescrizione;
  final String asseIconUrl;
  final double asseQtaPosseduta;
  final String asseTicker;
  final String asseCategoria;

  const Asset({
    this.asseId,
    required this.asseNome,
    required this.asseDescrizione,
    required this.asseIconUrl,
    required this.asseQtaPosseduta,
    required this.asseTicker,
    required this.asseCategoria,
  });

  // Converte una riga del Database in un oggetto Asset
  factory Asset.fromMap(Map<String, dynamic> map) {
    return Asset(
      asseId: map['ASSE_Id'] as int?,
      asseNome: map['ASSE_nome'] as String,
      asseDescrizione: map['ASSE_descrizione'] as String,
      asseIconUrl: map['ASSE_iconURL'] as String,
      asseQtaPosseduta: (map['ASSE_qtaPosseduta'] as num).toDouble(),
      asseTicker: map['ASSE_ticker'] as String,
      asseCategoria: map['ASSE_categoria'] as String,
    );
  }

  // Converte un oggetto Asset in una mappa per il Database
  Map<String, dynamic> toMap() {
    return {
      if (asseId != null) 'ASSE_Id': asseId,
      'ASSE_nome': asseNome,
      'ASSE_descrizione': asseDescrizione,
      'ASSE_iconURL': asseIconUrl,
      'ASSE_qtaPosseduta': asseQtaPosseduta,
      'ASSE_ticker': asseTicker,
      'ASSE_categoria': asseCategoria,
    };
  }
}