import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/calculo_service.dart';
import '../../data/models/abastecimento.dart';
import '../../data/repositories/config_repository.dart';
import '../../data/repositories/financas_repository.dart';
import '../../data/repositories/trip_repository.dart';
import '../../shared/metric_card.dart';
import '../abastecimento/abastecimento_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _tripRepo = TripRepository();
  final _financasRepo = FinancasRepository();
  final _configRepo = ConfigRepository();

  final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  ResumoFinanceiro? _resumo;
  double _metaDiaria = 300;
  double _metaMensal = 6000;
  double _faturadoNoMes = 0;
  List<Abastecimento> _ultimosAbastecimentos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() => _carregando = true);

    final hoje = DateTime.now();
    final inicioDia = DateTime(hoje.year, hoje.month, hoje.day);
    final inicioMes = DateTime(hoje.year, hoje.month, 1);

    final corridasHoje = await _tripRepo.listarDoDia(hoje);
    final corridasMes = await _tripRepo.listarEntre(
        inicioMes, hoje.add(const Duration(days: 1)));
    final despesasHoje = await _financasRepo.listarDespesasEntre(
        inicioDia, inicioDia.add(const Duration(days: 1)));

    final consumo = await _configRepo.consumoKmLitro();
    final precoLitro = await _configRepo.precoLitro();
    final custoPasse = await _configRepo.custoPasseDiario();
    final metaDiaria = await _configRepo.metaDiaria();
    final metaMensal = await _configRepo.metaMensal();

    final minutosOnline =
        corridasHoje.fold<int>(0, (soma, t) => soma + t.duracaoMinutos);

    final outrasDespesasHoje =
        despesasHoje.fold<double>(0, (s, d) => s + d.valor);

    final resumo = CalculoService.resumir(
      corridas: corridasHoje,
      custoPasse: custoPasse,
      outrasDespesas: outrasDespesasHoje,
      consumoKmPorLitro: consumo,
      precoLitro: precoLitro,
      tempoOnlineHoras: minutosOnline / 60,
    );

    final faturadoNoMes =
        corridasMes.fold<double>(0, (s, t) => s + t.valorBruto);

    final ultimosAbastecimentos =
        await _financasRepo.listarAbastecimentos(limite: 3);

    setState(() {
      _resumo = resumo;
      _metaDiaria = metaDiaria;
      _metaMensal = metaMensal;
      _faturadoNoMes = faturadoNoMes;
      _ultimosAbastecimentos = ultimosAbastecimentos;
      _carregando = false;
    });
  }

  Future<void> _abrirNovoAbastecimento() async {
    final salvou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AbastecimentoScreen()),
    );
    if (salvou == true) _carregar();
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando || _resumo == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final r = _resumo!;
    final metaBatida = r.ganhoBruto >= _metaDiaria;
    final faltaMeta = (_metaMensal - _faturadoNoMes).clamp(0, double.infinity);

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildMetaDiariaCard(r, metaBatida),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: [
              MetricCard(
                label: 'Ganho bruto',
                value: _moeda.format(r.ganhoBruto),
                icon: Icons.attach_money,
              ),
              MetricCard(
                label: 'Combustível',
                value: _moeda.format(r.combustivel),
                icon: Icons.local_gas_station,
                color: Colors.orange,
              ),
              MetricCard(
                label: 'Lucro líquido',
                value: _moeda.format(r.lucroLiquido),
                icon: Icons.savings,
                color: Colors.green,
              ),
              MetricCard(
                label: 'R\$ / hora',
                value: _moeda.format(r.ganhoPorHora),
                icon: Icons.trending_up,
              ),
              MetricCard(
                label: 'Km rodados',
                value: '${r.kmRodados.toStringAsFixed(1)} km',
                icon: Icons.route,
              ),
              MetricCard(
                label: 'Custo por km',
                value: _moeda.format(r.custoPorKm),
                icon: Icons.speed,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.blueGrey[50],
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Falta p/ meta mensal'),
                  Text(
                    _moeda.format(faltaMeta),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildAbastecimentosSection(),
        ],
      ),
    );
  }

  Widget _buildAbastecimentosSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Últimos abastecimentos',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: _abrirNovoAbastecimento,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Abastecer'),
                ),
              ],
            ),
            if (_ultimosAbastecimentos.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Nenhum abastecimento registrado ainda.',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              ..._ultimosAbastecimentos.map((a) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.local_gas_station,
                        color: Colors.orange),
                    title: Text(
                        '${a.litros.toStringAsFixed(1)} L — ${_moeda.format(a.valorTotal)}'),
                    subtitle:
                        Text('${DateFormat('dd/MM/yyyy').format(a.data)} • '
                            '${_moeda.format(a.precoPorLitro)}/L'),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaDiariaCard(ResumoFinanceiro r, bool metaBatida) {
    final progresso =
        (_metaDiaria > 0 ? r.ganhoBruto / _metaDiaria : 0).clamp(0.0, 1.0);

    return Card(
      color: metaBatida ? Colors.green[50] : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Meta diária', style: TextStyle(fontSize: 14)),
                Text(
                  '${_moeda.format(r.ganhoBruto)} / ${_moeda.format(_metaDiaria)} '
                  '${metaBatida ? '✅' : ''}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progresso.toDouble(),
                minHeight: 8,
                backgroundColor: Colors.grey[300],
                color: metaBatida ? Colors.green : Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
