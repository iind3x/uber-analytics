import 'package:flutter/material.dart';

import '../../data/repositories/config_repository.dart';

class ConfiguracoesScreen extends StatefulWidget {
  const ConfiguracoesScreen({super.key});

  @override
  State<ConfiguracoesScreen> createState() => _ConfiguracoesScreenState();
}

class _ConfiguracoesScreenState extends State<ConfiguracoesScreen> {
  final _repo = ConfigRepository();

  final _precoLitroCtrl = TextEditingController();
  final _consumoCtrl = TextEditingController();
  final _passeCtrl = TextEditingController();
  final _metaDiariaCtrl = TextEditingController();
  final _metaMensalCtrl = TextEditingController();
  final _minKmCtrl = TextEditingController();
  final _minHoraCtrl = TextEditingController();

  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    _precoLitroCtrl.text = (await _repo.precoLitro()).toStringAsFixed(2);
    _consumoCtrl.text = (await _repo.consumoKmLitro()).toStringAsFixed(1);
    _passeCtrl.text = (await _repo.custoPasseDiario()).toStringAsFixed(2);
    _metaDiariaCtrl.text = (await _repo.metaDiaria()).toStringAsFixed(0);
    _metaMensalCtrl.text = (await _repo.metaMensal()).toStringAsFixed(0);
    _minKmCtrl.text = (await _repo.minReaisKm()).toStringAsFixed(2);
    _minHoraCtrl.text = (await _repo.minReaisHora()).toStringAsFixed(0);
    setState(() => _carregando = false);
  }

  Future<void> _salvar() async {
    await _repo.salvarPrecoLitro(_parse(_precoLitroCtrl.text));
    await _repo.salvarConsumoKmLitro(_parse(_consumoCtrl.text));
    await _repo.salvarCustoPasseDiario(_parse(_passeCtrl.text));
    await _repo.salvarMetaDiaria(_parse(_metaDiariaCtrl.text));
    await _repo.salvarMetaMensal(_parse(_metaMensalCtrl.text));
    await _repo.salvarMinReaisKm(_parse(_minKmCtrl.text));
    await _repo.salvarMinReaisHora(_parse(_minHoraCtrl.text));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configurações salvas')),
      );
    }
  }

  double _parse(String v) => double.tryParse(v.replaceAll(',', '.')) ?? 0;

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _secao('Combustível'),
        _campo('Preço do litro (R\$)', _precoLitroCtrl),
        _campo('Consumo médio (km/litro)', _consumoCtrl),
        _secao('Custos'),
        _campo('Custo do passe (por dia, R\$)', _passeCtrl),
        _secao('Metas'),
        _campo('Meta diária (R\$)', _metaDiariaCtrl),
        _campo('Meta mensal (R\$)', _metaMensalCtrl),
        _secao('Quando uma corrida compensa'),
        _campo('Mínimo R\$ por km', _minKmCtrl),
        _campo('Mínimo R\$ por hora', _minHoraCtrl),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _salvar,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Salvar configurações'),
          ),
        ),
      ],
    );
  }

  Widget _secao(String titulo) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      );

  Widget _campo(String label, TextEditingController ctrl) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: label),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
      );
}
