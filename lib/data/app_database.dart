import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

//QUESTO è L'APPROCCIO DI ANDREA, SOSTANZIALMENTE IN QUESTO MODO STO SLEGANDO IL REPO
//DAL DB, SE UN GIORNO DECIDESSI DI CAMBIARE DB NON DOVREI TOCCARE QUESTO CODICE, POICHè IL REPO STA DICENDO
// OKAY "PASSAMI IL DB QUALUNQUE ESSO SIA, DA AppDatabase"
//se non avessi fatto questo, il repo sarebbe rimasto un pò dipendente dal DB, e se avessi cambiato DB avrei dovuto
//toccare questo codice
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase.instance;
});

class AppDatabase {
  //static variabile appartenente alla classe e non ai suoi oggetti, final: l'istanza non cambia mai -> pattern Singleton
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database; //se fosse stato final non potevo fare il passaggio dal null iniziale al dargli un valore quando istanzio il db

  AppDatabase._init(); //costruttore del db

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('crypto_insighta.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // Trova la cartella di sistema sicura per i database su Android/iOS
    final dbPath = await getDatabasesPath(); //final per dire che il valore non cambia
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: _onConfigure,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE Assets (
        ASSE_Id INTEGER PRIMARY KEY AUTOINCREMENT,
        ASSE_nome TEXT NOT NULL,
        ASSE_descrizione TEXT NOT NULL,
        ASSE_iconURL TEXT NOT NULL,
        ASSE_qtaPosseduta REAL NOT NULL,
        ASSE_ticker TEXT NOT NULL UNIQUE,
        ASSE_categoria TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE Transazione (
        TRAN_Id INTEGER PRIMARY KEY AUTOINCREMENT,
        TRAS_Id INTEGER NOT NULL,
        TRAN_tipo TEXT NOT NULL,
        TRAN_qta REAL NOT NULL,
        TRAN_prezzoUnitario REAL NOT NULL,
        TRAN_dataOra TEXT NOT NULL,
        TRAN_note TEXT NOT NULL,
        FOREIGN KEY (TRAS_Id) REFERENCES Assets (ASSE_Id) ON DELETE CASCADE
      )
    ''');


    await db.execute('''
      CREATE TABLE PriceHistory (
        PRHI_Id INTEGER PRIMARY KEY AUTOINCREMENT,
        PRAS_Id INTEGER NOT NULL,
        PRHI_prezzo REAL NOT NULL,
        PRHI_dataOra TEXT NOT NULL,
        FOREIGN KEY (PRAS_Id) REFERENCES Assets (ASSE_Id) ON DELETE CASCADE
      )
    ''');


    await db.rawInsert('''
      INSERT INTO Assets (ASSE_Id, ASSE_nome, ASSE_descrizione, ASSE_iconURL, ASSE_qtaPosseduta, ASSE_ticker, ASSE_categoria)
      VALUES (1, 'Bitcoin', 'La prima criptovaluta', 'https://coingecko.com', 0.0, 'BTC-EUR', 'Crypto')
    ''');
    await db.rawInsert('''
      INSERT INTO Assets (ASSE_Id, ASSE_nome, ASSE_descrizione, ASSE_iconURL, ASSE_qtaPosseduta, ASSE_ticker, ASSE_categoria)
      VALUES (2, 'Ethereum', 'La seconda criptovaluta', 'https://coingecko.com', 0.0, 'ETH-EUR', 'Crypto')
    ''');

    await db.rawInsert('''
      INSERT INTO Assets (ASSE_Id, ASSE_nome, ASSE_descrizione, ASSE_iconURL, ASSE_qtaPosseduta, ASSE_ticker, ASSE_categoria)
      VALUES (3, 'Apple', 'Azione', 'https://coingecko.com', 0.0, 'AAPL', 'Azione')
    ''');

    await db.rawInsert('''
      INSERT INTO Assets (ASSE_Id, ASSE_nome, ASSE_descrizione, ASSE_iconURL, ASSE_qtaPosseduta, ASSE_ticker, ASSE_categoria)
      VALUES (4, 'S&P500', 'ETF', 'https://coingecko.com', 0.0, '^GSPC', 'ETF')
    ''');
    await db.rawInsert('''
      INSERT INTO Assets (ASSE_Id, ASSE_nome, ASSE_descrizione, ASSE_iconURL, ASSE_qtaPosseduta, ASSE_ticker, ASSE_categoria)
      VALUES (5, 'NASDAQ 100', 'ETF Tech USA', 'https://coingecko.com', 0.0, '^NDX', 'ETF')
    ''');

    await db.rawInsert('''
      INSERT INTO Assets (ASSE_Id, ASSE_nome, ASSE_descrizione, ASSE_iconURL, ASSE_qtaPosseduta, ASSE_ticker, ASSE_categoria)
      VALUES (6, 'MSCI World', 'ETF Azionario Globale', 'https://coingecko.com', 0.0, 'URTH', 'ETF')
    ''');

    await db.rawInsert('''
      INSERT INTO Assets (ASSE_Id, ASSE_nome, ASSE_descrizione, ASSE_iconURL, ASSE_qtaPosseduta, ASSE_ticker, ASSE_categoria)
      VALUES (7, 'Euro Stoxx 50', 'ETF Azionario Europa', 'https://coingecko.com', 0.0, '^STOXX50E', 'ETF')
    ''');

    await db.rawInsert('''
      INSERT INTO Assets (ASSE_Id, ASSE_nome, ASSE_descrizione, ASSE_iconURL, ASSE_qtaPosseduta, ASSE_ticker, ASSE_categoria)
      VALUES (8, 'FTSE MIB', 'Indice Azionario Italiano', 'https://coingecko.com', 0.0, 'FTSEMIB.MI', 'ETF')
    ''');





  }

  // Abilita esplicitamente il supporto alle Foreign Key su SQLite
  Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  // Metodo di utility per chiudere il database quando l'app viene chiusa
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}

