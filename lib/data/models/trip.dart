/// Representa uma corrida registrada manualmente (Fase 1) ou capturada
/// automaticamente via Accessibility Service (Fase 2).
class Trip {
  final int? id;
  final DateTime inicio;
  final DateTime? fim;
  final double valorBruto;
  final double? kmCorrida; // km informado/capturado do Uber
  final double? kmReal; // km via GPS (Fase 3)
  final int duracaoMinutos;
  final bool compensou;

  Trip({
    this.id,
    required this.inicio,
    this.fim,
    required this.valorBruto,
    this.kmCorrida,
    this.kmReal,
    required this.duracaoMinutos,
    required this.compensou,
  });

  double get km => kmReal ?? kmCorrida ?? 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'inicio': inicio.toIso8601String(),
      'fim': fim?.toIso8601String(),
      'valor_bruto': valorBruto,
      'km_corrida': kmCorrida,
      'km_real': kmReal,
      'duracao_minutos': duracaoMinutos,
      'compensou': compensou ? 1 : 0,
    };
  }

  factory Trip.fromMap(Map<String, dynamic> map) {
    return Trip(
      id: map['id'] as int?,
      inicio: DateTime.parse(map['inicio'] as String),
      fim: map['fim'] != null ? DateTime.parse(map['fim'] as String) : null,
      valorBruto: (map['valor_bruto'] as num).toDouble(),
      kmCorrida: (map['km_corrida'] as num?)?.toDouble(),
      kmReal: (map['km_real'] as num?)?.toDouble(),
      duracaoMinutos: map['duracao_minutos'] as int,
      compensou: (map['compensou'] as int) == 1,
    );
  }
}
