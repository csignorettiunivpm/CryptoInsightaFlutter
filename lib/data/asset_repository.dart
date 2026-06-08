import 'dart:developer' as developer;

import 'package:cryptoinsightaflutter/data/yahoo_finance_service.dart';
import 'package:cryptoinsightaflutter/data/app_database.dart';
import 'package:cryptoinsightaflutter/domain/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart' hide Transaction;

import '../domain/PrezzoDTO.dart';
import '../domain/asset.dart';
import '../domain/price_history.dart';


// Espone il repository a tutta l'app attraverso Riverpod, lo faccio perchè altrimenti si crerebbero copie separate
//dello stesso repo creandomi ridondanza e inconsistenza
// di fatto questo mi permette di congelare sia l'istanza db che le api, senza reistanziarle ogni volta
//per il db allora avrei potuto anche fare come per le api (cioè non checckare che sia unica istanza)
//ma per sicurezza si fa, se mi scordassi, potrei comunque fare AppDatabase() da qualche parte e far crashare
//mentre così anche se faccio AppDatabase() l'istanza è unica e non ho problemi
final assetRepositoryProvider = Provider<AssetRepository>((ref) {
  // Passiamo le istanze singleton del DB e del servizio di rete
  final dbLocale = ref.watch(databaseProvider);
  return AssetRepository(
    db: dbLocale,
    api: YahooFinanceService(),
  );
});

class AssetRepository {
  final AppDatabase db;
  final YahooFinanceService api;

  AssetRepository({required this.db, required this.api});

  // OPERAZIONI SU ASSET

  Future<List<Asset>> ottieniTuttiAsset() async{
    final database = await db.database;
    final List<Map<String, dynamic>> assets = await database.query('Assets', orderBy: 'ASSE_ticker ASC');
    // Converte la lista di mappe JSON negli oggetti stabili del Domain Layer (asset)
    return List.generate(assets.length, (i) => Asset.fromMap(assets[i]));

  }
  Future<List<Asset>> ottieniAssetPosseduti() async{
    final database = await db.database;
    final List<Map<String, dynamic>> assets = await database.query('Assets', orderBy: 'ASSE_ticker ASC', where: 'ASSE_qtaPosseduta > 0');
    // Converte la lista di mappe JSON negli oggetti stabili del Domain Layer (asset)
    return List.generate(assets.length, (i) => Asset.fromMap(assets[i]));

  }

  Future<List<Asset>> ottieniAssetNonPosseduti() async{
    final database = await db.database;
    final List<Map<String, dynamic>> assets = await database.query('Assets', orderBy: 'ASSE_ticker ASC', where: 'ASSE_qtaPosseduta = 0');
    // Converte la lista di mappe JSON negli oggetti stabili del Domain Layer (asset)
    return List.generate(assets.length, (i) => Asset.fromMap(assets[i]));

  }

  Future<int> inserisciNuovoAsset(Asset asset) async {
    final database = await db.database;

    return await database.insert('Assets', asset.toMap());
  }

  // OPERAZIONI SU TRANSAZIONI

  Future<void> insertTransazione(Transaction transaction)async{
    final database = await db.database;

    //qui come in Kotlin ci faccio la transazione SQL per inserimento transazione + modfica qta asset
    await database.transaction((tran) async{
      await tran.insert('Transazione', transaction.toMap());

      final List<Map<String, dynamic>> assetMappato = await tran.query(
        'Assets',
        where: 'ASSE_Id = ?',
        whereArgs: [transaction.trasId],
      );
      print("Sa fe");

      if(assetMappato.isNotEmpty)
      {
        //assetMappato è comunque una lista, quindi devo chiapparmi il primo
        final asset = Asset.fromMap(assetMappato.first);
        double qtaPosseduta = asset.asseQtaPosseduta;

        if(transaction.tranTipo.toUpperCase() == 'BUY'){
          qtaPosseduta = transaction.tranQta + qtaPosseduta;
        }else{
          if(qtaPosseduta - transaction.tranQta < 0){
            qtaPosseduta = 0.0;
          }else
          {
            qtaPosseduta = qtaPosseduta - transaction.tranQta;
          }
        }

        await tran.update(
            'Assets',
            {'ASSE_qtaPosseduta': qtaPosseduta},
            where: 'ASSE_Id = ?',
            whereArgs: [transaction.trasId],
        );
      }
    });
  }

  Future<PrezzoDTO?> recuperaEMemorizzaPrezziAssetByAssetAndDate(Asset asset, int dataRichiesta) async {
    final database = await db.database;
    //per cercare di ovviare ad altre possibili richieste, non prendo solo quella data, ma da quella data alla prima data disponibile nel mio DB
    // di base sto supponendo che l'utente richieda una data precedente a quelel salvate nel db -> non so se sia pericolo, vediamo

    final List<Map<String, dynamic>> firstDBTimestampForThisAsset = await database.rawQuery(
      'SELECT MIN(PRHI_dataOra) as min_date FROM PriceHistory WHERE PRAS_Id = ?',
      [asset.asseId],
    );
    final datoDB = firstDBTimestampForThisAsset.first['min_date'];
    var dataPrimoPrezzoDisponibile = null;
    if(datoDB is int){
      dataPrimoPrezzoDisponibile = datoDB;
    }else
    {
      dataPrimoPrezzoDisponibile = int.tryParse(datoDB.toString());
    }
    List<PrezzoDTO> prezziScaricati = await api.ottieniPrezziAssetDaDataFinoAPrimaDataDisponibile(asset.asseTicker, dataRichiesta, dataPrimoPrezzoDisponibile);
    mappaEInserisciPrezzi(prezziScaricati, asset, false);
    return prezziScaricati.where((prezzoScaricato) => prezzoScaricato.timestamp == dataRichiesta).firstOrNull;
  }

  Future<void> recuperaEMemorizzaPrezziAssetByAsset(Asset asset) async {
    final database = await db.database;

    final List<Map<String, dynamic>> ultimoPrezzoMappato = await database.query(
      'PriceHistory',
      where: 'PRAS_Id = ?',
      whereArgs: [asset.asseId],
      orderBy: 'PRHI_dataOra DESC',
      limit: 1,
    );

    int? timestampPartenza;
    List<PrezzoDTO> prezziScaricati;
    developer.log("!Sincronizzo mercato per: ${asset.asseTicker}", name: "appl");

    if (ultimoPrezzoMappato.isEmpty) {
       prezziScaricati = await api.ottieniPrezziAsset(asset.asseTicker, null);
       await mappaEInserisciPrezzi(prezziScaricati, asset);
    }else{
      final ultimoPrezzo = PriceHistory.fromMap(ultimoPrezzoMappato.first);
      timestampPartenza = ultimoPrezzo.prhiDataOra;
      int trentaMinutiFa = timestampPartenza - 1800000;

      DateTime timestampPartemzaDateTime = DateTime.fromMillisecondsSinceEpoch(timestampPartenza);
      DateTime trentaMinutiFaDateTime = DateTime.fromMillisecondsSinceEpoch(trentaMinutiFa);

      if(timestampPartemzaDateTime.isBefore(trentaMinutiFaDateTime)){
        prezziScaricati = await api.ottieniPrezziAsset(asset.asseTicker, timestampPartenza);
        developer.log("Prendo da API: ${asset.asseTicker}", name: "appl");
        await mappaEInserisciPrezzi(prezziScaricati, asset);
      }else{
        developer.log("Dati fresci salto API: ${asset.asseTicker}", name: "appl");
      }

    }

  }

  Future<void> mappaEInserisciPrezzi(List<PrezzoDTO> prezziScaricati, Asset asset,
      [bool lastDateToActual = true]) async {
    try {
      if (prezziScaricati.isEmpty) return;

      final oraAttualeDelTelefono = DateTime.now().millisecondsSinceEpoch;

      final prezziMappati = prezziScaricati.asMap().entries.map((prezzoChiaveValore) {
        final index = prezzoChiaveValore.key;          // index
        final prezzoDTO = prezzoChiaveValore.value;    // oggetto PrezzoDTO

        final isUltimo = (index == prezziScaricati.length - 1);


        print("ora attuale telefono: ${oraAttualeDelTelefono},");
        return PriceHistory(
          asseId: asset.asseId!,
          prhiPrezzo: prezzoDTO.close,

          prhiDataOra: (isUltimo && lastDateToActual)
              ? oraAttualeDelTelefono
              : prezzoDTO.timestamp,
        );
      }).toList();

      // Inserimento nel database SQLite dentro la transazione
      final database = await db.database;
      await database.transaction((txn) async {
        for (var record in prezziMappati) {
          await txn.insert(
            'PriceHistory',
            record.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      });

    } catch (e) {
      print(e);
    }
  }

  Future<PriceHistory?> ottieniUltimoPrezzoAsset(int idAsset) async {
    final database = await db.database;

    final List<Map<String, dynamic>> ultimoPrezzoMappato = await database.query(
      'PriceHistory',
      where: 'PRAS_Id = ?',
      whereArgs: [idAsset],
      orderBy: 'PRHI_dataOra DESC',
      limit: 1,
    );

    if(ultimoPrezzoMappato.isNotEmpty){
      return PriceHistory.fromMap(ultimoPrezzoMappato.first);
    }else{
      return null;
    }

  }

  Future<List<Transaction>> getTransactionsByAsset(asse_id) async {
    final database = await db.database;

    final List<Map<String, dynamic>> transazioniMappate = await database.query(
      'Transazione',
      where: 'TRAS_Id = ?',
      whereArgs: [asse_id]
    );
    return List.generate(transazioniMappate.length, (i) => Transaction.fromMap(transazioniMappate[i]));
  }

  Future<PriceHistory?> getYesterdayPrice(int idAsset, int prhiDataOra) async {
    final database = await db.database;

    final List<Map<String, dynamic>> priceHistoryMappati = await database.query(
        'PriceHistory',
        where: 'PRAS_Id = ? AND PRHI_dataOra <= ?',
        whereArgs: [idAsset, prhiDataOra - 86400000],
        orderBy: 'PRHI_dataOra DESC',
        limit: 1,
    );
    if (priceHistoryMappati.isNotEmpty) {
      return PriceHistory.fromMap(priceHistoryMappati.first);
    }

    return null;
  }

  Future<List<PriceHistory>> ottieniPrezziAssetByAsset(int idAsset) async {
    final database = await db.database;
    final List<Map<String, dynamic>> prezziMappati = await database.query(
        'PriceHistory',
        where: 'PRAS_Id = ?',
        whereArgs: [idAsset],
        orderBy: 'PRHI_dataOra ASC',
    );

    return List.generate(prezziMappati.length, (i) => PriceHistory.fromMap(prezziMappati[i]));
  }

  Future<void> eliminaTransazioneEAggiornaAsset(Transaction transazione) async {
    final database = await db.database;

    await database.transaction((txn) async {
      await txn.delete(
        'Transazione',
        where: 'TRAN_Id = ?',
        whereArgs: [transazione.tranId],
      );

      double variazione = transazione.tranTipo.toUpperCase() == "BUY"
          ? -transazione.tranQta
          : transazione.tranQta;


      await txn.rawUpdate('''
        UPDATE Assets 
        SET ASSE_qtaPosseduta = ASSE_qtaPosseduta + ? 
        WHERE ASSE_Id = ?
      ''', [variazione, transazione.trasId]);
    });
  }

  Future<PriceHistory?> getPriceByDate(int? asseId, int daDataConvertita, int aData) async {
    final database = await db.database;
    final List<Map<String, dynamic>> prezzomappato = await database.query(
      'PriceHistory',
      where: 'PRAS_Id = ? AND PRHI_dataOra BETWEEN ? AND ?',
      whereArgs: [asseId, daDataConvertita, aData],
      limit: 1,
    );
    if (prezzomappato.isNotEmpty) {
      return PriceHistory.fromMap(prezzomappato.first);
    }

    return null;
  }

  Future<void> eliminaAsset(Asset asset) async {
    final database = await db.database;

    await database.transaction((txn) async {
      //siccome transaction è delete on cascade
      //si eliminano da sole le transazioni associate
      await txn.delete(
        'Assets',
        where: 'ASSE_Id = ?',
        whereArgs: [asset.asseId],
      );


      await txn.insert('Assets', {
        'ASSE_nome': asset.asseNome,
        'ASSE_descrizione': asset.asseDescrizione,
        'ASSE_iconURL': asset.asseIconUrl,
        'ASSE_qtaPosseduta': 0.0,
        'ASSE_ticker': asset.asseTicker,
        'ASSE_categoria': asset.asseCategoria,
      });
    });
  }

  Future<List<Transaction>> getAllTransactions() async {
    final database = await db.database;

    final List<Map<String, dynamic>> transazioniMappate = await database.query('Transazione');
    return List.generate(transazioniMappate.length, (i) => Transaction.fromMap(transazioniMappate[i]));
  }








}


