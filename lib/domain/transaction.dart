class Transaction {
  final int? tranId;
  final int trasId;
  final String tranTipo;
  final double tranQta;
  final double tranPrezzoUnitario;
  final int tranDataOra;
  final String tranNote;

  const Transaction({
    this.tranId,
    required this.trasId,
    required this.tranTipo,
    required this.tranQta,
    required this.tranPrezzoUnitario,
    required this.tranDataOra,
    required this.tranNote,
  });

  factory Transaction.fromMap(Map<String, dynamic> map) {
    // blocco per bug di conversione da int a date time
    final dataOraGrezza = map['TRAN_dataOra'];
    int dataCalcolataInMilli;
    if (dataOraGrezza is int) {
      dataCalcolataInMilli = dataOraGrezza;
    } else if (dataOraGrezza is String) {
      dataCalcolataInMilli = int.parse(dataOraGrezza);
    } else {
      dataCalcolataInMilli = DateTime.now().millisecondsSinceEpoch;
    }

    return Transaction(
      tranId: map['TRAN_Id'] as int?,
      trasId: map['TRAS_Id'] as int,
      tranTipo: map['TRAN_tipo'] as String,
      tranQta: (map['TRAN_qta'] as num).toDouble(),
      tranPrezzoUnitario: (map['TRAN_prezzoUnitario'] as num).toDouble(),
      tranDataOra: dataCalcolataInMilli,
      tranNote: map['TRAN_note'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (tranId != null) 'TRAN_Id': tranId,
      'TRAS_Id': trasId,
      'TRAN_tipo': tranTipo,
      'TRAN_qta': tranQta,
      'TRAN_prezzoUnitario': tranPrezzoUnitario,
      'TRAN_dataOra': tranDataOra,
      'TRAN_note': tranNote,
    };
  }
}