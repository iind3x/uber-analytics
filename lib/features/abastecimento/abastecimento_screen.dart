import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/abastecimento.dart';
import '../../data/repositories/financas_repository.dart';

class AbastecimentoScreen extends StatefulWidget {
  const AbastecimentoScreen({super.key});

  @override
  State<AbastecimentoScreen> createState() => _AbastecimentoScreenState();
}

class _AbastecimentoScreenState extends State<AbastecimentoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _litrosCtrl = TextEditingController();
  final _valorCtrl = TextEditingController();
  final _odometroCtrl = TextEditingController();

  final _repo = FinancasRepository();
  final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  DateTime _data = DateTime.now();
  double? _precoPorLitroPreview;

  void _atualizarPreview() {
    final litros = double.tryParse(_litrosCtrl.text.replaceAll(',', '.'));
    final valor = double.tryParse(_valorCtrl.text.replaceAll(',', '.'));

    setState(() {
      _precoPorLitroPreview = (litros != null && valor != null && litros > 0)
          ? valor / litros
          : null;
    });
  }

  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (escolhida != null) setState(() => _data = escolhida);
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final litros = double.parse(_litrosCtrl.text.replaceAll(',', '.'));
    final valor = double.parse(_valorCtrl.text.replaceAll(',', '.'));
    final odometro = _odometroCtrl.text.trim().isEmpty
        ? null
        : double.tryParse(_odometroCtrl.text.replaceAll(',', '.'));

    final abastecimento = Abastecimento(
      data: _data,
      litros: litros,
      valorTotal: valor,
      kmOdometro: odometro,
    );

    await _repo.inserirAbastecimento(abastecimento);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _litrosCtrl.dispose();
    _valorCtrl.dispose();
    _odometroCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dataFormatada = DateFormat('dd/MM/yyyy').format(_data);

    return Scaffold(
      appBar: AppBar(title: const Text('Novo abastecimento')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: _escolherData,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Data',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(dataFormatada),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _litrosCtrl,
                decoration: const InputDecoration(
                  labelText: 'Litros abastecidos',
                  prefixIcon: Icon(Icons.local_gas_station),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => (v == null ||
                        double.tryParse(v.replaceAll(',', '.')) == null)
                    ? 'Informe um valor válido'
                    : null,
                onChanged: (_) => _atualizarPreview(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _valorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Valor total pago (R\$)',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => (v == null ||
                        double.tryParse(v.replaceAll(',', '.')) == null)
                    ? 'Informe um valor válido'
                    : null,
                onChanged: (_) => _atualizarPreview(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _odometroCtrl,
                decoration: const InputDecoration(
                  labelText: 'Km no odômetro (opcional)',
                  prefixIcon: Icon(Icons.speed),
                  helperText:
                      'Preencher ajuda a calcular o consumo médio real do carro',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 20),
              if (_precoPorLitroPreview != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Preço pago por litro: ${_moeda.format(_precoPorLitroPreview)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _salvar,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Salvar abastecimento'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
