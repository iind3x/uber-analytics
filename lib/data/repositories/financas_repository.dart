import '../db/app_database.dart';
import '../models/abastecimento.dart';

class FinancasRepository {
  final _dbProvider = AppDatabase.instance;

  // ---------- Abastecimentos ----------

  Future<int> inserirAbastecimento(Abastecimento a) async {
    final db = await _dbProvider.database;
    return db.insert('abastecimentos', a.toMap());
  }

  Future<List<Abastecimento>> listarAbastecimentos({int limite = 30}) async {
    final db = await _dbProvider.database;
    final rows = await db.query(
      'abastecimentos',
      orderBy: 'data DESC',
      limit: limite,
    );
    return rows.map(Abastecimento.fromMap).toList();
  }

  /// Consumo médio (km/litro) calculado a partir dos últimos abastecimentos
  /// e do km rodado registrado nas corridas entre eles.
  Future<double?> consumoMedioKmPorLitro() async {
    final abastecimentos = await listarAbastecimentos(limite: 2);
    if (abastecimentos.length < 2) return null;

    final maisRecente = abastecimentos[0];
    final anterior = abastecimentos[1];

    if (maisRecente.kmOdometro == null || anterior.kmOdometro == null) {
      return null;
    }

    final kmPercorridos = maisRecente.kmOdometro! - anterior.kmOdometro!;
    if (kmPercorridos <= 0 || maisRecente.litros <= 0) return null;

    return kmPercorridos / maisRecente.litros;
  }

  // ---------- Despesas ----------

  Future<int> inserirDespesa(Despesa d) async {
    final db = await _dbProvider.database;
    return db.insert('despesas', d.toMap());
  }

  Future<List<Despesa>> listarDespesasEntre(
      DateTime inicio, DateTime fim) async {
    final db = await _dbProvider.database;
    final rows = await db.query(
      'despesas',
      where: 'data >= ? AND data < ?',
      whereArgs: [inicio.toIso8601String(), fim.toIso8601String()],
    );
    return rows.map(Despesa.fromMap).toList();
  }
}
