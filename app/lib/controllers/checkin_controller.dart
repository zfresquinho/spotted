import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:spotted/models/checkin.dart';
import 'package:spotted/models/spot.dart';
import '../services/api_service.dart';
import 'package:geolocator/geolocator.dart';

class CheckinController extends ChangeNotifier {
  final ApiService _api;
  CheckinController({ApiService? api}) : _api = api ?? ApiService();

  List<Checkin> checkins = [];
  bool aCarregar = false;
  String? erro;
  String? mensagem;

  /// Quanto tempo o aviso (verde ou vermelho) fica no ecrã de Check-in.
  static const duracaoAviso = Duration(seconds: 10);
  Timer? _temporizadorAviso;

  /// Apaga o aviso do último check-in (ex.: ao mudar de separador).
  void limparAvisos() {
    _temporizadorAviso?.cancel();
    if (erro == null && mensagem == null) return;
    erro = null;
    mensagem = null;
    notifyListeners();
  }

  /// Depois de mostrar um resultado, apaga-o sozinho ao fim de [duracaoAviso],
  /// para um "fora da área" antigo não ficar no ecrã até reabrir a app.
  void _agendarLimpeza() {
    _temporizadorAviso?.cancel();
    if (erro == null && mensagem == null) return;
    _temporizadorAviso = Timer(duracaoAviso, limparAvisos);
  }

  @override
  void dispose() {
    _temporizadorAviso?.cancel();
    super.dispose();
  }

  Future<void> carregar() async {
    aCarregar = true;
    erro = null;
    notifyListeners();
    try {
      checkins = await _api.listarCheckinAtivos();
    } catch (e) {
      erro = 'Não foi possível carregar os checkins. Verifica a ligação.';
    } finally {
      aCarregar = false;
      notifyListeners();
    }
  }

  /// Última posição lida no GPS: é usada no check-in a seguir,
  /// para não pedirmos a localização duas vezes.
  Position? _posicao;

  /// Pede autorização e lê a posição. Se falhar, preenche o [erro] e devolve null.
  Future<Position?> _obterPosicao() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      erro = "Serviço de localização desativado";
      return null;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        erro = "Permissão de localização negada, não podemos fazer o check-in";
        return null;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      erro =
          "Permissão de localização negada permanentemente, não podemos fazer o check-in";
      return null;
    }
    return Geolocator.getCurrentPosition();
  }

  /// Lê o GPS e devolve os 5 spots mais perto, do mais perto para o mais longe,
  /// cada um com a distância em metros. Lista vazia se não houver localização.
  Future<List<({Spot spot, double metros})>> spotsMaisPerto(
      List<Spot> spots) async {
    if (aCarregar) return [];
    aCarregar = true;
    erro = null;
    mensagem = null;
    notifyListeners();
    try {
      _posicao = await _obterPosicao();
      final pos = _posicao;
      if (pos == null) return [];
      final comDistancia = [
        for (final s in spots)
          (
            spot: s,
            metros: Geolocator.distanceBetween(
                pos.latitude, pos.longitude, s.latitude, s.longitude),
          ),
      ]..sort((a, b) => a.metros.compareTo(b.metros));
      return comDistancia.take(5).toList();
    } catch (e) {
      erro = e.toString().replaceFirst('Exception: ', '');
      return [];
    } finally {
      aCarregar = false;
      notifyListeners();
      _agendarLimpeza(); // ex.: "Serviço de localização desativado"
    }
  }

  Future<void> iniciarCheckin(int idSpot) async {
    if (aCarregar) return;
    aCarregar = true;
    erro = null;
    mensagem = null;
    notifyListeners();

    try {
      // Reaproveita a posição lida ao procurar os spots; se não houver, lê agora.
      final pos = _posicao ?? await _obterPosicao();
      if (pos == null) return;
      mensagem = await _api.checkinGps(
        idSpot: idSpot,
        latitude: pos.latitude,
        longitude: pos.longitude,
        accuracy: pos.accuracy,
      );
      await carregar();
    } catch (e) {
      erro = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _posicao = null; // a próxima vez lê de novo (a pessoa pode ter-se mexido)
      aCarregar = false;
      notifyListeners();
      _agendarLimpeza();
    }
  }

  Future<bool> iniciarCheckinQr(String qr) async {
    if (aCarregar) return false;
    aCarregar = true;
    erro = null;
    mensagem = null;
    notifyListeners();
    try {
      mensagem = await _api.checkinQr(qr);
      await carregar();
    } catch (e) {
      erro = e.toString().replaceFirst('Exception: ', '');
    } finally {
      aCarregar = false;
      notifyListeners();
      _agendarLimpeza();
    }
    return mensagem != null;
  }

  Future<void> terminarCheckin(int idCheckin) async {
    if (aCarregar) return;
    aCarregar = true;
    erro = null;
    mensagem = null;
    notifyListeners();
    try {
      await _api.terminarCheckin(idCheckin);
      await carregar();
    } catch (e) {
      erro = e.toString().replaceFirst('Exception: ', '');
    } finally {
      aCarregar = false;
      notifyListeners();
      _agendarLimpeza();
    }
  }
}
