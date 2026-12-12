import 'package:spotted/models/bebida.dart';

/// Model: representa um spot tal como chega da API (GET /api/spots).
class Spot {
  final int id;
  final String nome;
  final String? descricao;
  final String morada;
  final double latitude;
  final double longitude;
  final int nivelPreco;
  final String zona;
  final String tipo;
  final double? media;
  final int nAvaliacoes;
  final double? mediaAmbiente;
  final int? pessoasAgora;
  final String? horaAbertura;
  final double? mediaMusica;
  final double? mediaPreco;
  final double? mediaServico;
  final String? horaFecho;
  final List<BebidaAvaliada> cocktails;

  const Spot(
      {required this.id,
      required this.nome,
      this.descricao,
      required this.morada,
      required this.latitude,
      required this.longitude,
      required this.nivelPreco,
      required this.zona,
      required this.tipo,
      this.media,
      required this.nAvaliacoes,
      this.pessoasAgora,
      this.horaAbertura,
      this.mediaAmbiente,
      this.mediaMusica,
      this.horaFecho,
      this.mediaPreco,
      this.mediaServico,
      this.cocktails = const []});

  factory Spot.fromJson(Map<String, dynamic> json) => Spot(
      id: json['id'] as int,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String?,
      morada: json['morada'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      nivelPreco: json['nivelPreco'] as int,
      zona: json['zona'] as String,
      tipo: json['tipo'] as String,
      media: (json['media'] as num?)?.toDouble(),
      nAvaliacoes: json['nAvaliacoes'] as int,
      mediaAmbiente: (json['mediaAmbiente'] as num?)?.toDouble(),
      pessoasAgora: json['pessoasAgora'] as int?,
      horaAbertura: json['horaAbertura'] as String?,
      mediaMusica: (json['mediaMusica'] as num?)?.toDouble(),
      mediaPreco: (json['mediaPreco'] as num?)?.toDouble(),
      mediaServico: (json['mediaServico'] as num?)?.toDouble(),
      horaFecho: (json["horaFecho"] as String?),
      cocktails: (json['cocktails'] as List<dynamic>? ?? [])
    .map((e) => BebidaAvaliada.fromJson(e as Map<String, dynamic>))
    .toList(),);

  String get precoEmEuros => '€' * nivelPreco;

  /// Foto ilustrativa conforme o tipo de spot (usada na ficha e no check-in).
  String get foto {
    switch (tipo) {
      case 'Discoteca':        return 'assets/images/spot_discoteca.jpg';
      case 'Rooftop':          return 'assets/images/spot_rooftop.jpg';
      case 'Bar de cocktails': return 'assets/images/spot_cocktails.jpg';
      case 'Tasca':            return 'assets/images/spot_tasca.jpg';
      case 'Música ao vivo':   return 'assets/images/spot_musica.jpg';
      default:                 return 'assets/images/spot_bar.jpg';
    }
  }
}
