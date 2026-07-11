import 'package:flutter/material.dart';

import '../../core/calculo_service.dart';
import '../../data/models/trip.dart';
import '../../data/repositories/config_repository.dart';
import '../../data/repositories/trip_repository.dart';

class NovaCorridaScreen extends StatefulWidget {
  const NovaCorridaScreen({super.key});

  @override
  State<NovaCorridaScreen> createState() => _NovaCorridaScreenState();
}

class _NovaCorridaScreenState extends State<NovaCorridaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _valorCtrl = TextEditingController();
  final _kmCtrl = TextEditingController();
  final _minutosCtrl = TextEditingController();

  final _tripRepo = TripRepository();
  final _configRepo = ConfigRepository();

  bool? _compensaPreview;

  Future<void> _atualizarPreview() async {
    final valor = double.tryParse(_valorCtrl.text.replaceAll(',', '.'));
    final km = double.tryParse(_kmCtrl.text.replaceAll(',', '.'));
    final minutos = int.tryParse(_minutosCtrl.text);

    if (valor == null || km == null || minutos == null) {
      setState(() => _compensaPreview = null);
      return;
    }

    final minKm = await _configRepo.minReaisKm();
    final minHora = await _configRepo.minReaisHora();

    setState(() {
      _compensaPreview = CalculoService.corridaCompensa(
        valor: valor,
        km: km,
        minutosEstimados: minutos,
        minReaisPorKm: minKm,
        minReaisPorHora: minHora,
      );
    });
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final valor = double.parse(_valorCtrl.text.replaceAll(',', '.'));
    final km = double.parse(_kmCtrl.text.replaceAll(',', '.'));
    final minutos = int.parse(_minutosCtrl.text);

    final agora = DateTime.now();
    final trip = Trip(
      inicio: agora.subtract(Duration(minutes: minutos)),
      fim: agora,
      valorBruto: valor,
      kmCorrida: km,
      duracaoMinutos: minutos,
      compensou: _compensaPreview ?? false,
    );

    await _tripRepo.inserir(trip);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _valorCtrl.dispose();
    _kmCtrl.dispose();
    _minutosCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova corrida')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _valorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Valor da corrida (R\$)',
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
                controller: _kmCtrl,
                decoration: const InputDecoration(
                  labelText: 'Distância (km)',
                  prefixIcon: Icon(Icons.route),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => (v == null ||
                        double.tryParse(v.replaceAll(',', '.')) == null)
                    ? 'Informe um km válido'
                    : null,
                onChanged: (_) => _atualizarPreview(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _minutosCtrl,
                decoration: const InputDecoration(
                  labelText: 'Duração (minutos)',
                  prefixIcon: Icon(Icons.timer),
                ),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || int.tryParse(v) == null)
                    ? 'Informe minutos válidos'
                    : null,
                onChanged: (_) => _atualizarPreview(),
              ),
              const SizedBox(height: 20),
              if (_compensaPreview != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _compensaPreview!
                        ? Colors.green.withValues(alpha: 0.15)
                        : Colors.red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _compensaPreview! ? Icons.check_circle : Icons.cancel,
                        color: _compensaPreview! ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _compensaPreview!
                            ? 'Essa corrida compensa'
                            : 'Essa corrida não compensa',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _salvar,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Salvar corrida'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
