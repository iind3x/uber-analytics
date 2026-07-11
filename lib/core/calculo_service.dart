import '../data/models/trip.dart';

/// Resumo financeiro de um período (dia, semana ou mês).
class ResumoFinanceiro {
  final double ganhoBruto;
  final double combustivel;
  final double custoPasse;
  final double outrasDespesas;
  final double kmRodados;
  final double tempoOnlineHoras;

  ResumoFinanceiro({
    required this.ganhoBruto,
    required this.combustivel,
    required this.custoPasse,
    required this.outrasDespesas,
    required this.kmRodados,
    required this.tempoOnlineHoras,
  });

  double get lucroLiquido =>
      ganhoBruto - combustivel - custoPasse - outrasDespesas;

  double get ganhoPorHora =>
      tempoOnlineHoras > 0 ? lucroLiquido / tempoOnlineHoras : 0;

  double get custoPorKm => kmRodados > 0
      ? (combustivel + custoPasse + outrasDespesas) / kmRodados
      : 0;

  double get ganhoPorLitro {
    // Aproximação: usa combustível gasto no período e um preço médio
    // implícito para inferir litros consumidos, quando não há registro
    // direto de abastecimento no período.
    if (combustivel <= 0) return 0;
    return ganhoBruto / (combustivel / _precoLitroReferencia);
  }

  static const double _precoLitroReferencia = 6.0; // sobrescrito nas Configurações
}

class CalculoService {
  /// Determina se uma oferta de corrida compensa, com base nos limites
  /// configurados pelo usuário (Fase 2 vai alimentar isso automaticamente
  /// com dados capturados; no MVP o usuário confere manualmente).
  static bool corridaCompensa({
    required double valor,
    required double km,
    required int minutosEstimados,
    required double minReaisPorKm,
    required double minReaisPorHora,
  }) {
    if (km <= 0 || minutosEstimados <= 0) return false;
    final reaisPorKm = valor / km;
    final reaisPorHora = valor / (minutosEstimados / 60);
    return reaisPorKm >= minReaisPorKm && reaisPorHora >= minReaisPorHora;
  }

  static double custoCombustivel({
    required double kmRodados,
    required double consumoKmPorLitro,
    required double precoLitro,
  }) {
    if (consumoKmPorLitro <= 0) return 0;
    return (kmRodados / consumoKmPorLitro) * precoLitro;
  }

  static ResumoFinanceiro resumir({
    required List<Trip> corridas,
    required double custoPasse,
    required double outrasDespesas,
    required double consumoKmPorLitro,
    required double precoLitro,
    required double tempoOnlineHoras,
  }) {
    final ganhoBruto =
        corridas.fold<double>(0, (soma, t) => soma + t.valorBruto);
    final kmRodados = corridas.fold<double>(0, (soma, t) => soma + t.km);
    final combustivel = custoCombustivel(
      kmRodados: kmRodados,
      consumoKmPorLitro: consumoKmPorLitro,
      precoLitro: precoLitro,
    );

    return ResumoFinanceiro(
      ganhoBruto: ganhoBruto,
      combustivel: combustivel,
      custoPasse: custoPasse,
      outrasDespesas: outrasDespesas,
      kmRodados: kmRodados,
      tempoOnlineHoras: tempoOnlineHoras,
    );
  }
}
