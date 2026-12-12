import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferências guardadas no telemóvel (ficam mesmo depois de fechar a app
/// ou terminar sessão). Por agora só a da localização.
class PreferenciasController extends ChangeNotifier {
  static const _chaveLocalizacao = 'localizacao_permitida';

  bool localizacao = true;

  /// Lê o valor guardado. É chamado no main, antes de a app arrancar,
  /// para o mapa já saber se pode usar o GPS.
  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    localizacao = prefs.getBool(_chaveLocalizacao) ?? true;
  }

  Future<void> definirLocalizacao(bool valor) async {
    localizacao = valor;
    notifyListeners(); // o interruptor e o mapa atualizam logo
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_chaveLocalizacao, valor);
  }
}
