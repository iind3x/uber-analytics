import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Camada única de acesso ao SQLite. Singleton simples — suficiente para
/// o volume de dados de um app de uso pessoal (algumas dezenas de
/// registros por dia).
class AppDatabase {
  AppDatabase._internal();
  static final AppDatabase instance = AppDatabase._internal();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'uber_analytics.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE trips (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            inicio TEXT NOT NULL,
            fim TEXT,
            valor_bruto REAL NOT NULL,
            km_corrida REAL,
            km_real REAL,
            duracao_minutos INTEGER NOT NULL,
            compensou INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE abastecimentos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            data TEXT NOT NULL,
            litros REAL NOT NULL,
            valor_total REAL NOT NULL,
            km_odometro REAL
          )
        ''');

        await db.execute('''
          CREATE TABLE despesas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tipo TEXT NOT NULL,
            valor REAL NOT NULL,
            data TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE sessoes_online (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            inicio TEXT NOT NULL,
            fim TEXT
          )
        ''');
      },
    );
  }
}
