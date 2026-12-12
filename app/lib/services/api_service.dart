import 'package:spotted/models/historico.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotted/models/bebida.dart';
import 'package:spotted/models/utilizador.dart';
import '../models/consumo.dart';
import '../models/spot.dart';
import '../models/checkin.dart';
import '../utils/config.dart';

/// Service: única camada que fala com a API REST.
class ApiService {
  final http.Client _client;
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Spot>> listarSpots({int? zona}) async {
    final uri = Uri.parse('${Config.apiBaseUrl}/spots')
        .replace(queryParameters: zona == null ? null : {'zona': '$zona'});
    final resposta = await _client.get(uri);
    if (resposta.statusCode != 200) {
      throw Exception('Erro ${resposta.statusCode} ao obter spots');
    }
    final lista = jsonDecode(utf8.decode(resposta.bodyBytes)) as List<dynamic>;
    return lista.map((e) => Spot.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Spot> obterSpot(int id) async {
    final resposta = await _client.get(
      Uri.parse('${Config.apiBaseUrl}/spots/$id'),
    );
    if (resposta.statusCode != 200) {
      throw Exception('Erro ${resposta.statusCode} ao obter spots');
    }
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));

    return Spot.fromJson(corpo as Map<String, dynamic>);
  }

  Future<String> avaliarSpot({
    required int idSpot,
    required int ambiente,
    required int musica,
    required int preco,
    required int servico,
    String? comentario,
  }) async {
    final resposta = await _client.post(
      Uri.parse("${Config.apiBaseUrl}/spots/$idSpot/avaliacoes"),
      headers: await _cabecalhos(),
      body: jsonEncode({
        "ambiente": ambiente,
        "musica": musica,
        "preco": preco,
        "servico": servico,
        "comentario": comentario,
      }),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 201) {
      throw Exception(corpo["erro"] ??
          corpo["message"] ??
          "Erro ${resposta.statusCode} ao avaliar o spot");
    }
    return corpo["mensagem"] as String;
  }

  //post /api/auth/register

  Future<String?> registar({
    required String nome,
    required String email,
    required String password,
    required DateTime datenacimento,
  }) async {
    final resposta = await _client.post(
      Uri.parse('${Config.apiBaseUrl}/auth/registar'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nome': nome,
        'email': email,
        'password': password,
        'data_nascimento': datenacimento.toIso8601String().substring(0, 10),
        'aceitou_rgpd': true,
      }),
    );
    if (resposta.statusCode == 201) return null;
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    return corpo['message'] ??
        'Erro ${resposta.statusCode} ao registar utilizador';
  }

  Future<String> login(
      {required String email, required String password}) async {
    final resposta = await _client.post(
      Uri.parse("${Config.apiBaseUrl}/auth/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200) {
      throw Exception(corpo["message"] ?? "Erro${resposta.statusCode}");
    }
    return corpo["token"] as String;
  }

  Future<Map<String, String>> _cabecalhos() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  Future<List<Bebida>> listarBebidas() async {
    final resposta =
        await _client.get(Uri.parse('${Config.apiBaseUrl}/bebidas'));

    if (resposta.statusCode != 200) {
      throw Exception("Erro ${resposta.statusCode} ao obter bebidas");
    }
    final lista = jsonDecode(utf8.decode(resposta.bodyBytes)) as List<dynamic>;
    return lista
        .map((e) => Bebida.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Devolve o consumo e, se a bebida puder ser avaliada (RF15), os dados
  /// para o diálogo; senão o segundo valor é null.
  Future<(Consumo, BebidaParaAvaliar?)> registarConsumo(int idBebida) async {
    final resposta = await _client.post(
      Uri.parse("${Config.apiBaseUrl}/noites/atual/consumos"),
      headers: await _cabecalhos(),
      body: jsonEncode({"idBebida": idBebida}),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 201) {
      throw Exception(
          corpo["message"] ?? "Erro ${resposta.statusCode} ao registar bebida");
    }
    final json = corpo as Map<String, dynamic>;
    final avaliar = json["avaliar"] == null
        ? null
        : BebidaParaAvaliar.fromJson(json["avaliar"] as Map<String, dynamic>);
    return (Consumo.fromJson(json), avaliar);
  }

  Future<void> avaliarBebida({
    required int idCheckin,
    required int idBebidaSpot,
    required int nota,
    String? comentario,
  }) async {
    final resposta = await _client.post(
      Uri.parse("${Config.apiBaseUrl}/checkins/$idCheckin/avaliacoes-bebida"),
      headers: await _cabecalhos(),
      body: jsonEncode({
        "idBebidaSpot": idBebidaSpot,
        "nota": nota,
        "comentario": comentario,
      }),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 201) {
      throw Exception(corpo["erro"] ??
          corpo["message"] ??
          "Erro ${resposta.statusCode} ao avaliar a bebida");
    }
  }

  Future<(List<Consumo>, double?, String?)> obterNoiteAtual() async {
    final resposta = await _client.get(
      Uri.parse("${Config.apiBaseUrl}/noites/atual"),
      headers: await _cabecalhos(),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200) {
      throw Exception(
          corpo["message"] ?? "Erro ${resposta.statusCode} ao obter consumos");
    }
    final consumos = (corpo["consumos"] as List<dynamic>)
        .map((e) => Consumo.fromJson(e as Map<String, dynamic>))
        .toList();
    final pesoKg = (corpo["pesoKg"] as num?)?.toDouble();
    final sexo = corpo["sexo"] as String?;
    return (consumos, pesoKg, sexo);
  }

  Future<String> checkinQr(String codigoQR) async {
    final resposta = await _client.post(
      Uri.parse("${Config.apiBaseUrl}/checkins/qr"),
      headers: await _cabecalhos(),
      body: jsonEncode({"codigoQR": codigoQR}),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200 && resposta.statusCode != 201) {
      throw Exception(corpo["erro"] ??
          corpo["message"] ??
          "Erro ${resposta.statusCode} ao fazer check-in");
    }
    return corpo["mensagem"] as String;
  }

  Future<String> checkinGps({
    required int idSpot,
    required double latitude,
    required double longitude,
    required double accuracy,
  }) async {
    final resposta = await _client.post(
      Uri.parse("${Config.apiBaseUrl}/checkins/gps"),
      headers: await _cabecalhos(),
      body: jsonEncode({
        "idSpot": idSpot,
        "latitude": latitude,
        "longitude": longitude,
        "accuracy": accuracy,
      }),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200 && resposta.statusCode != 201) {
      throw Exception(corpo["erro"] ??
          corpo["message"] ??
          "Erro ${resposta.statusCode} ao fazer check-in");
    }
    return corpo["mensagem"] as String;
  }

  Future<List<NoiteResumo>> listarNoites() async {
    final resposta = await _client.get(
      Uri.parse("${Config.apiBaseUrl}/noites"),
      headers: await _cabecalhos(),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200) {
      throw Exception(
          corpo["message"] ?? "Erro ${resposta.statusCode} ao obter as noites");
    }
    final lista = corpo as List<dynamic>;
    return lista
        .map((e) => NoiteResumo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<SpotVisitado>> listarSpotsVisitados() async {
    final resposta = await _client.get(
      Uri.parse("${Config.apiBaseUrl}/checkins/spots"),
      headers: await _cabecalhos(),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200) {
      throw Exception(corpo["erro"] ??
          corpo["message"] ??
          "Erro ${resposta.statusCode} ao obter os spots visitados");
    }
    final lista = corpo as List<dynamic>;
    return lista
        .map((e) => SpotVisitado.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Checkin>> listarCheckinAtivos() async {
    final resposta = await _client.get(
      Uri.parse("${Config.apiBaseUrl}/checkins/ativos"),
      headers: await _cabecalhos(),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200) {
      throw Exception(corpo["erro"] ??
          corpo["message"] ??
          "Erro ${resposta.statusCode} ao obter check-ins ativos");
    }
    final lista = corpo as List<dynamic>;
    return lista
        .map((e) => Checkin.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> terminarCheckin(int idCheckin) async {
    final resposta = await _client.post(
      Uri.parse("${Config.apiBaseUrl}/checkins/$idCheckin/checkout"),
      headers: await _cabecalhos(),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200) {
      throw Exception(corpo["erro"] ??
          corpo["message"] ??
          "Erro ${resposta.statusCode} ao terminar check-in");
    }
  }

  Future<Utilizador> obterPerfil() async {
    final resposta = await _client.get(
      Uri.parse("${Config.apiBaseUrl}/auth/perfil"),
      headers: await _cabecalhos(),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200) {
      throw Exception(
          corpo["message"] ?? 'Erro ${resposta.statusCode}  ao obter Perfil');
    }
    return Utilizador.fromJson(corpo as Map<String, dynamic>);
  }

  Future<void> atualizarPeso(double peso) async {
    final resposta = await _client.put(
      Uri.parse("${Config.apiBaseUrl}/auth/peso"),
      headers: await _cabecalhos(),
      body: jsonEncode({"pesoKg": peso}),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200) {
      throw Exception(
          corpo["message"] ?? 'Erro ${resposta.statusCode}  ao adicionar Peso');
    }
  }

  Future<void> atualizarsexo(String sexo) async {
    final resposta = await _client.put(
      Uri.parse("${Config.apiBaseUrl}/auth/sexo"),
      headers: await _cabecalhos(),
      body: jsonEncode({"sexo": sexo}),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200) {
      throw Exception(
          corpo["message"] ?? 'Erro ${resposta.statusCode}  ao adicionar Sexo');
    }
  }

  Future<void> atualizarEmail(String email) async {
    final resposta = await _client.put(
      Uri.parse("${Config.apiBaseUrl}/auth/email"),
      headers: await _cabecalhos(),
      body: jsonEncode({"email": email}),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200) {
      throw Exception(
          corpo["message"] ?? 'Erro ${resposta.statusCode} ao alterar o email');
    }
  }

  Future<Map<String, dynamic>> exportarDados() async {
    final resposta = await _client.get(
      Uri.parse("${Config.apiBaseUrl}/auth/exportar"),
      headers: await _cabecalhos(),
    );
    final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode != 200) {
      throw Exception(
          corpo["message"] ?? 'Erro ${resposta.statusCode} ao exportar dados');
    }
    return corpo as Map<String, dynamic>;
  }

  Future<void> eliminarConta() async {
    final resposta = await _client.delete(
      Uri.parse("${Config.apiBaseUrl}/auth/conta"),
      headers: await _cabecalhos(),
    );
    if (resposta.statusCode != 200) {
      final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
      throw Exception(
          corpo["message"] ?? 'Erro ${resposta.statusCode} ao eliminar conta');
    }
  }
}
