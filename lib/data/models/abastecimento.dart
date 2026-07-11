class Abastecimento {
  final int? id;
  final DateTime data;
  final double litros;
  final double valorTotal;
  final double? kmOdometro;

  Abastecimento({
    this.id,
    required this.data,
    required this.litros,
    required this.valorTotal,
    this.kmOdometro,
  });

  double get precoPorLitro => litros > 0 ? valorTotal / litros : 0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'data': data.toIso8601String(),
        'litros': litros,
        'valor_total': valorTotal,
        'km_odometro': kmOdometro,
      };

  factory Abastecimento.fromMap(Map<String, dynamic> map) => Abastecimento(
        id: map['id'] as int?,
        data: DateTime.parse(map['data'] as String),
        litros: (map['litros'] as num).toDouble(),
        valorTotal: (map['valor_total'] as num).toDouble(),
        kmOdometro: (map['km_odometro'] as num?)?.toDouble(),
      );
}

enum TipoDespesa { passe, manutencao, outro }

class Despesa {
  final int? id;
  final TipoDespesa tipo;
  final double valor;
  final DateTime data;

  Despesa({
    this.id,
    required this.tipo,
    required this.valor,
    required this.data,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'tipo': tipo.name,
        'valor': valor,
        'data': data.toIso8601String(),
      };

  factory Despesa.fromMap(Map<String, dynamic> map) => Despesa(
        id: map['id'] as int?,
        tipo: TipoDespesa.values.firstWhere((t) => t.name == map['tipo']),
        valor: (map['valor'] as num).toDouble(),
        data: DateTime.parse(map['data'] as String),
      );
}
