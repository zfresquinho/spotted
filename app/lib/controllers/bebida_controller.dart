import 'package:flutter/foundation.dart';
import 'package:spotted/utils/bac_calculador.dart';
import '../models/bebida.dart'; // novo
import '../services/api_service.dart';
import '../models/consumo.dart';

class NoiteController extends ChangeNotifier {
  final ApiService _api;
  NoiteController({ApiService? api}) : _api = api ?? ApiService();

  List<Bebida> bebidas = [];
  List<Consumo> consumos = [];
  DateTime? iniciadaEm;
  bool aCarregar = false;
  String? erro;
  double? pesoKg;
  String? sexo;

  Future<void> carregar() async {
    aCarregar = true;
    erro = null;
    notifyListeners();
    try {
      bebidas = await _api.listarBebidas();
      final (lista, peso, s) = await _api.obterNoiteAtual();
      consumos = lista;
      pesoKg = peso;
      sexo = s;
    } catch (e) {
      erro = 'Não foi possível carregar a noite. Verifica a ligação.';
    } finally {
      aCarregar = false;
      notifyListeners();
    }
  }

  /// Regista a bebida. Devolve os dados para avaliar (RF15) se o servidor
  /// disser que esta bebida pode ser avaliada; senão null.
  Future<BebidaParaAvaliar?> adicionarBebida(int idBebida) async {
    try {
      final (novo, avaliar) = await _api.registarConsumo(idBebida);
      consumos.add(novo);
      return avaliar;
    } catch (e) {
      erro = "Não foi possivel registar a bebida";
      return null;
    } finally {
      notifyListeners();
    }
  }

  /// RF15: devolve null se correu bem, senão a mensagem de erro do servidor.
  Future<String?> avaliarBebida(
      BebidaParaAvaliar b, int nota, String? comentario) async {
    try {
      await _api.avaliarBebida(
        idCheckin: b.idCheckin,
        idBebidaSpot: b.idBebidaSpot,
        nota: nota,
        comentario: comentario,
      );
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  BACCalculador? get calculador {
    if (pesoKg == null || sexo == null) {
      return null;
    }
    return BACCalculador(
      pesoKg: pesoKg!,
      sexo: sexo!,
      consumos: consumos,
    );
  }
}
