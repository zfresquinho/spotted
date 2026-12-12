import 'package:flutter/foundation.dart';

import '../models/spot.dart';
import '../services/api_service.dart';

/// Controller: guarda o estado dos spots e avisa as views quando muda.
class SpotController extends ChangeNotifier {
  final ApiService _api;
  SpotController({ApiService? api}) : _api = api ?? ApiService();

  List<Spot> spots = [];
  bool aCarregar = false;
  String? erro;
  // Filtros com várias opções ao mesmo tempo (vazio = sem filtro)
  final Set<String> filtroTipos = {};
  final Set<String> filtroZonas = {};
  final Set<int> filtroPrecos = {};
  double? filtroMedia; // classificação mínima (ex.: 4.0), só uma de cada vez

  String filtroPesquisa = "";

  List<String> get tipo => spots.map((s) => s.tipo).toSet().toList();

  List<String> get zonas => spots.map((s) => s.zona).toSet().toList()..sort();

  /// Há algum filtro escolhido? (mostra a bolinha rosa no botão dos filtros)
  bool get temFiltros =>
      filtroTipos.isNotEmpty ||
      filtroZonas.isNotEmpty ||
      filtroPrecos.isNotEmpty ||
      filtroMedia != null;

  void definirPesquisa(String texto) {
    filtroPesquisa = texto.trim().toLowerCase();
    notifyListeners();
  }

  // Se a opção já estava escolhida tira-a, senão junta-a
  void _alternar<T>(Set<T> filtro, T valor) {
    if (!filtro.remove(valor)) filtro.add(valor);
    notifyListeners();
  }

  void alternarTipo(String tipo) => _alternar(filtroTipos, tipo);
  void alternarZona(String zona) => _alternar(filtroZonas, zona);
  void alternarPreco(int preco) => _alternar(filtroPrecos, preco);

  void definirMedia(double? media) {
    filtroMedia = media;
    notifyListeners();
  }

  void limparFiltros() {
    filtroTipos.clear();
    filtroZonas.clear();
    filtroPrecos.clear();
    filtroMedia = null;
    notifyListeners();
  }

  /// RF18: spots com pessoas com check-in ativo, do mais cheio para o menos.
  List<Spot> get spotsEmAlta =>
      spots.where((s) => (s.pessoasAgora ?? 0) > 0).toList()
        ..sort((a, b) => (b.pessoasAgora ?? 0).compareTo(a.pessoasAgora ?? 0));

  List<Spot> get spotsFiltrados => spots
      .where((s) =>
          (filtroTipos.isEmpty || filtroTipos.contains(s.tipo)) &&
          (filtroZonas.isEmpty || filtroZonas.contains(s.zona)) &&
          (filtroPrecos.isEmpty || filtroPrecos.contains(s.nivelPreco)) &&
          (filtroMedia == null || (s.media ?? 0) >= filtroMedia!) &&
          (filtroPesquisa.isEmpty ||
              s.nome.toLowerCase().contains(filtroPesquisa) ||
              s.zona.toLowerCase().contains(filtroPesquisa)))
      .toList();

  Future<void> carregar({int? zona}) async {
    aCarregar = true;
    erro = null;
    notifyListeners();
    try {
      spots = await _api.listarSpots(zona: zona);
    } catch (e) {
      erro = 'Não foi possível carregar os spots. Verifica a ligação.';
    } finally {
      aCarregar = false;
      notifyListeners();
    }
  }

  Future<Spot> obterDetalhes(int id) => _api.obterSpot(id);

  Future<String?> avaliar(int idSpot, int ambiente, int musica, int preco,
      int servico, String? comentario) async {
    try {
      await _api.avaliarSpot(
        idSpot: idSpot,
        ambiente: ambiente,
        musica: musica,
        preco: preco,
        servico: servico,
        comentario: comentario,
      );
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }
}
