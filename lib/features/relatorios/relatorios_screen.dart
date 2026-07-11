import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/trip_repository.dart';

/// Relatório semanal simples: faturamento bruto por dia da semana.
/// Serve de base para os relatórios diário/mensal da Fase 3 — mesma lógica,
/// apenas trocando o agrupamento do período.
class RelatoriosScreen extends StatefulWidget {
  const RelatoriosScreen({super.key});

  @override
  State<RelatoriosScreen> createState() => _RelatoriosScreenState();
}

class _RelatoriosScreenState extends State<RelatoriosScreen> {
  final _tripRepo = TripRepository();
  final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  List<double> _totaisPorDia = List.filled(7, 0);
  bool _carregando = true;

  static const _labelsDias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final hoje = DateTime.now();
    final inicioSemana = hoje.subtract(Duration(days: hoje.weekday - 1));
    final inicioSemanaSemHora =
        DateTime(inicioSemana.year, inicioSemana.month, inicioSemana.day);

    final corridas = await _tripRepo.listarEntre(
      inicioSemanaSemHora,
      inicioSemanaSemHora.add(const Duration(days: 7)),
    );

    final totais = List<double>.filled(7, 0);
    for (final trip in corridas) {
      final indiceDia = trip.inicio.weekday - 1; // 0 = segunda
      totais[indiceDia] += trip.valorBruto;
    }

    setState(() {
      _totaisPorDia = totais;
      _carregando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    final maiorValor = _totaisPorDia.reduce((a, b) => a > b ? a : b);
    final indiceMelhorDia = _totaisPorDia.indexOf(maiorValor);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Faturamento por dia (semana atual)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) => Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(_labelsDias[value.toInt()]),
                      ),
                    ),
                  ),
                ),
                barGroups: List.generate(7, (i) {
                  return BarChartGroupData(x: i, barRods: [
                    BarChartRodData(
                      toY: _totaisPorDia[i],
                      width: 18,
                      borderRadius: BorderRadius.circular(4),
                      color: i == indiceMelhorDia
                          ? Colors.green
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ]);
                }),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (maiorValor > 0)
            Card(
              child: ListTile(
                leading: const Icon(Icons.emoji_events, color: Colors.amber),
                title: Text('Melhor dia: ${_labelsDias[indiceMelhorDia]}'),
                subtitle: Text('Faturou ${_moeda.format(maiorValor)}'),
              ),
            ),
        ],
      ),
    );
  }
}
