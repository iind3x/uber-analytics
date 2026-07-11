import 'package:shared_preferences/shared_preferences.dart';

/// Guarda as configurações simples do usuário: preço do combustível,
/// consumo do carro, custo do passe, metas e limites de "compensa/não
/// compensa". Usa SharedPreferences por ser leve e não precisar de schema.
class ConfigRepository {
  static const _kPrecoLitro = 'preco_litro';
  static const _kConsumoKmLitro = 'consumo_km_litro';
  static const _kCustoPasseDiario = 'custo_passe_diario';
  static const _kMetaDiaria = 'meta_diaria';
  static const _kMetaMensal = 'meta_mensal';
  static const _kMinReaisKm = 'min_reais_km';
  static const _kMinReaisHora = 'min_reais_hora';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> salvarPrecoLitro(double valor) async =>
      (await _prefs).setDouble(_kPrecoLitro, valor);
  Future<double> precoLitro() async =>
      (await _prefs).getDouble(_kPrecoLitro) ?? 6.0;

  Future<void> salvarConsumoKmLitro(double valor) async =>
      (await _prefs).setDouble(_kConsumoKmLitro, valor);
  Future<double> consumoKmLitro() async =>
      (await _prefs).getDouble(_kConsumoKmLitro) ?? 10.0;

  Future<void> salvarCustoPasseDiario(double valor) async =>
      (await _prefs).setDouble(_kCustoPasseDiario, valor);
  Future<double> custoPasseDiario() async =>
      (await _prefs).getDouble(_kCustoPasseDiario) ?? 0.0;

  Future<void> salvarMetaDiaria(double valor) async =>
      (await _prefs).setDouble(_kMetaDiaria, valor);
  Future<double> metaDiaria() async =>
      (await _prefs).getDouble(_kMetaDiaria) ?? 300.0;

  Future<void> salvarMetaMensal(double valor) async =>
      (await _prefs).setDouble(_kMetaMensal, valor);
  Future<double> metaMensal() async =>
      (await _prefs).getDouble(_kMetaMensal) ?? 6000.0;

  Future<void> salvarMinReaisKm(double valor) async =>
      (await _prefs).setDouble(_kMinReaisKm, valor);
  Future<double> minReaisKm() async =>
      (await _prefs).getDouble(_kMinReaisKm) ?? 1.80;

  Future<void> salvarMinReaisHora(double valor) async =>
      (await _prefs).setDouble(_kMinReaisHora, valor);
  Future<double> minReaisHora() async =>
      (await _prefs).getDouble(_kMinReaisHora) ?? 25.0;
}
