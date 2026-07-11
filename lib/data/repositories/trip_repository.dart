import '../db/app_database.dart';
import '../models/trip.dart';

class TripRepository {
  final _dbProvider = AppDatabase.instance;

  Future<int> inserir(Trip trip) async {
    final db = await _dbProvider.database;
    return db.insert('trips', trip.toMap());
  }

  Future<List<Trip>> listarDoDia(DateTime dia) async {
    final db = await _dbProvider.database;
    final inicioDia = DateTime(dia.year, dia.month, dia.day);
    final fimDia = inicioDia.add(const Duration(days: 1));

    final rows = await db.query(
      'trips',
      where: 'inicio >= ? AND inicio < ?',
      whereArgs: [inicioDia.toIso8601String(), fimDia.toIso8601String()],
      orderBy: 'inicio DESC',
    );
    return rows.map(Trip.fromMap).toList();
  }

  Future<List<Trip>> listarEntre(DateTime inicio, DateTime fim) async {
    final db = await _dbProvider.database;
    final rows = await db.query(
      'trips',
      where: 'inicio >= ? AND inicio < ?',
      whereArgs: [inicio.toIso8601String(), fim.toIso8601String()],
      orderBy: 'inicio ASC',
    );
    return rows.map(Trip.fromMap).toList();
  }

  Future<void> remover(int id) async {
    final db = await _dbProvider.database;
    await db.delete('trips', where: 'id = ?', whereArgs: [id]);
  }
}
