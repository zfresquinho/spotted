import 'bebida.dart';

class Consumo {
  final int id;
  final DateTime consumidoEm;
  final Bebida bebida;

  const Consumo(
      {required this.id, required this.consumidoEm, required this.bebida});

  factory Consumo.fromJson(Map<String, dynamic> json) => Consumo(
        id: json["id"] as int,
        consumidoEm: DateTime.parse(json["consumidoEm"] as String),
        bebida: Bebida(
          id: json["idBebida"] as int,
          nome: json["nome"] as String,
          categoria: json["categoria"] as String,
          volumeMl: json["volumeMl"] as int,
          teorAlcool: (json["teorAlcool"] as num).toDouble(),
        ),
      );

  double get gramasAlcool => bebida.gramasAlcool;
}

/// RF15: vem com o consumo quando a bebida pode ser avaliada
/// (check-in ativo num spot que a tem na carta e ainda sem avaliação).
class BebidaParaAvaliar {
  final int idCheckin;
  final int idBebidaSpot; // linha da carta (bebida_spot)
  final String spot;
  final String bebida; // nome na carta

  const BebidaParaAvaliar({
    required this.idCheckin,
    required this.idBebidaSpot,
    required this.spot,
    required this.bebida,
  });

  factory BebidaParaAvaliar.fromJson(Map<String, dynamic> json) =>
      BebidaParaAvaliar(
        idCheckin: json["idCheckin"] as int,
        idBebidaSpot: json["idBebidaSpot"] as int,
        spot: json["spot"] as String,
        bebida: json["bebida"] as String,
      );
}
