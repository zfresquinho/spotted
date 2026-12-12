import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:spotted/services/api_service.dart';
import '../models/utilizador.dart';
import '../models/historico.dart';

class UtilizadorController extends ChangeNotifier {
  final ApiService _api;
  UtilizadorController({ApiService? api}) : _api = api ?? ApiService();

  Utilizador? utilizador;
  bool aCarregar = false;
  String? erro;
  List<NoiteResumo> noites = [];
  List<SpotVisitado> spotsVisitados = [];

  Future<void> carregar() async {
    aCarregar = true;
    erro = null;
    notifyListeners();
    try {
      utilizador = await _api.obterPerfil();
    } catch (e) {
      erro = "Não foi possivel carregar o perfil";
    }
    // Histórico à parte: se falhar, o perfil aparece na mesma (só sem histórico).
    try {
      noites = await _api.listarNoites();
      spotsVisitados = await _api.listarSpotsVisitados();
    } catch (e) {
      noites = [];
      spotsVisitados = [];
    } finally {
      aCarregar = false;
      notifyListeners();
    }
  }

  Future<String?> guardarDados(double peso, String sexo) async {
    try {
      await _api.atualizarPeso(peso);
      await _api.atualizarsexo(sexo);
      await carregar();

      return null;
    } catch (e) {
      return "Não foi possível guardar os dados";
    }
  }

  /// Muda o email. Devolve null se correu bem, senão a mensagem de erro
  /// do servidor (ex.: "Email já registado.").
  Future<String?> alterarEmail(String email) async {
    try {
      await _api.atualizarEmail(email);
      await carregar();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<String?> exportarDados() async {
    try {
      final dados = await _api.exportarDados();
      return const JsonEncoder.withIndent("  ").convert(dados);
    } catch (e) {
      return null;
    }
  }

  Future<bool> eliminarConta() async {
    try {
      await _api.eliminarConta();
      utilizador = null;
      return true;
    } catch (e) {
      return false;
    }
  }
}
